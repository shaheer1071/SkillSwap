import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen>
    with SingleTickerProviderStateMixin {
  bool _isSignUp = false;
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _obscureCode = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isSignUp = !_isSignUp;
      _error = null;
      _formKey.currentState?.reset();
      _confirmCtrl.clear();
      _codeCtrl.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _error = null; });
    _isSignUp ? await _signUp() : await _signIn();
  }

  Future<void> _signUp() async {
    if (_codeCtrl.text.trim() != AppConstants.adminSecretCode) {
      setState(() {
        _error = 'Invalid admin registration code. Contact the developer.';
        _isLoading = false;
      });
      return;
    }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(cred.user!.uid)
          .set({
        'uid': cred.user!.uid,
        'name': 'Admin',
        'email': _emailCtrl.text.trim(),
        'role': 'admin',
        'isBlocked': false,
        'bio': '',
        'city': '',
        'photoUrl': null,
        'fcmToken': null,
        'canTeach': [],
        'wantToLearn': [],
        'rating': 0.0,
        'sessionsCount': 0,
        'totalHours': 0,
        'endorsements': {},
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (mounted) context.go('/admin');
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'email-already-in-use' => 'An account with this email already exists.',
          'weak-password' => 'Password too weak — use at least 6 characters.',
          'invalid-email' => 'Invalid email address.',
          _ => e.message ?? 'Registration failed.',
        };
        _isLoading = false;
      });
    } catch (_) {
      setState(() { _error = 'Something went wrong. Please try again.'; _isLoading = false; });
    }
  }

  Future<void> _signIn() async {
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(cred.user!.uid)
          .get();
      final data = doc.data() ?? {};
      final isAdmin = data['role'] == 'admin' || data['isAdmin'] == true;
      if (!doc.exists || !isAdmin) {
        await FirebaseAuth.instance.signOut();
        setState(() {
          _error = 'Access denied. This account does not have admin privileges.';
          _isLoading = false;
        });
        return;
      }
      if (mounted) context.go('/admin');
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'user-not-found' => 'No admin account with this email. Please sign up first.',
          'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
          'invalid-email' => 'Invalid email address.',
          'too-many-requests' => 'Too many failed attempts. Try again later.',
          _ => e.message ?? 'Sign in failed.',
        };
        _isLoading = false;
      });
    } catch (_) {
      setState(() { _error = 'Something went wrong. Please try again.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient header ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              height: 268,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F0C29), Color(0xFF1E1B4B), Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(children: [
                Positioned(
                  top: -50, right: -50,
                  child: Container(
                    width: 200, height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(8),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new,
                                size: 16, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(children: [
                          Container(
                            width: 54, height: 54,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: const Color(0xFF818CF8).withAlpha(100),
                                  width: 1.5),
                            ),
                            child: const Icon(Icons.admin_panel_settings_rounded,
                                size: 28, color: Color(0xFF818CF8)),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Admin Portal',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5)),
                              Text('SkillSwap Platform',
                                  style: TextStyle(
                                      color: Colors.white.withAlpha(160),
                                      fontSize: 13)),
                            ],
                          ),
                        ]),
                        const SizedBox(height: 22),
                        // Sign In / Sign Up toggle tabs
                        Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(children: [
                            _TabBtn(label: 'Sign In', active: !_isSignUp,
                                onTap: () { if (_isSignUp) _toggleMode(); }),
                            _TabBtn(label: 'Sign Up', active: _isSignUp,
                                onTap: () { if (!_isSignUp) _toggleMode(); }),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),

          // ── Form card ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              transform: Matrix4.translationValues(0, -20, 0),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isSignUp ? 'Create Admin Account' : 'Welcome Back, Admin',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isSignUp
                          ? 'Enter your details and the admin code to register.'
                          : 'Sign in to manage the SkillSwap platform.',
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 22),

                    // Email
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Admin email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
                    ),
                    const SizedBox(height: 14),

                    // Password
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscurePass,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePass
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscurePass = !_obscurePass),
                        ),
                      ),
                      validator: (v) => v!.length >= 6 ? null : 'Minimum 6 characters',
                    ),

                    // Sign-up only fields
                    if (_isSignUp) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          hintText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                            onPressed: () =>
                                setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        validator: (v) =>
                            v == _passCtrl.text ? null : 'Passwords do not match',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _codeCtrl,
                        obscureText: _obscureCode,
                        decoration: InputDecoration(
                          hintText: 'Admin registration code',
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureCode
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                            onPressed: () =>
                                setState(() => _obscureCode = !_obscureCode),
                          ),
                        ),
                        validator: (v) => v!.isNotEmpty ? null : 'Enter the admin code',
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF818CF8).withAlpha(60)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded,
                                size: 15, color: Color(0xFF4F46E5)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'The admin code is set by the developer. Without the correct code, registration will be rejected.',
                                style: TextStyle(
                                    fontSize: 12, color: Color(0xFF4F46E5), height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Error message
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withAlpha(12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.error.withAlpha(40)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.block_rounded, size: 16, color: AppTheme.error),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_error!,
                                  style: const TextStyle(
                                      color: AppTheme.error, fontSize: 13, height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // Submit button
                    Center(
                      child: SizedBox(
                        width: 240,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E1B4B),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF1E1B4B).withAlpha(100),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 4,
                            shadowColor: const Color(0xFF1E1B4B).withAlpha(80),
                          ),
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18, height: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Icon(
                                  _isSignUp
                                      ? Icons.person_add_rounded
                                      : Icons.login_rounded,
                                  size: 18),
                          label: Text(
                            _isLoading
                                ? 'Please wait...'
                                : _isSignUp
                                    ? 'Create Admin Account'
                                    : 'Sign In as Admin',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Toggle link
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(
                        _isSignUp
                            ? 'Already have an admin account?  '
                            : "Don't have an admin account?  ",
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: _isLoading ? null : _toggleMode,
                        child: Text(
                          _isSignUp ? 'Sign In' : 'Sign Up',
                          style: const TextStyle(
                              color: Color(0xFF4F46E5),
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Not an admin?  ',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13)),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: const Text('Back to Login',
                            style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF1E1B4B) : Colors.white.withAlpha(160),
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
