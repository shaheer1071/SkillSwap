import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/skill_chip.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String? _selectedCity;
  XFile? _photoFile;
  Uint8List? _photoBytes;
  List<SkillEntry> _canTeach = [];
  List<String> _wantToLearn = [];

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.name;
      _bioCtrl.text = user.bio;
      _selectedCity = user.city.isNotEmpty ? user.city : null;
      _canTeach = List.from(user.canTeach);
      _wantToLearn = List.from(user.wantToLearn);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _photoFile = picked;
        _photoBytes = bytes;
      });
    }
  }

  void _addTeachSkill() {
    String skill = '';
    String proficiency = 'Beginner';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          title: const Text('Add Skill to Teach'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Autocomplete<String>(
                optionsBuilder: (t) => AppConstants.popularSkills
                    .where((s) => s.toLowerCase().contains(t.text.toLowerCase())),
                onSelected: (s) => skill = s,
                fieldViewBuilder: (_, c, n, onS) => TextField(
                  controller: c,
                  focusNode: n,
                  decoration: const InputDecoration(hintText: 'Skill name'),
                  onChanged: (v) => skill = v,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: proficiency,
                items: AppConstants.proficiencyLevels
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setD(() => proficiency = v!),
                decoration: const InputDecoration(labelText: 'Proficiency'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (skill.trim().isNotEmpty) {
                  setState(() => _canTeach.add(SkillEntry(skill: skill.trim(), proficiency: proficiency)));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      }),
    );
  }

  void _addLearnSkill() {
    String skill = '';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Skill to Learn'),
        content: Autocomplete<String>(
          optionsBuilder: (t) => AppConstants.popularSkills
              .where((s) => s.toLowerCase().contains(t.text.toLowerCase())),
          onSelected: (s) => skill = s,
          fieldViewBuilder: (_, c, n, onS) => TextField(
            controller: c,
            focusNode: n,
            decoration: const InputDecoration(hintText: 'Skill name'),
            onChanged: (v) => skill = v,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (skill.trim().isNotEmpty) {
                setState(() => _wantToLearn.add(skill.trim()));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userProv = context.read<UserProvider>();
    final auth = context.read<AuthStateProvider>();
    final existing = userProv.user;

    final updated = UserModel(
      uid: auth.user!.uid,
      name: _nameCtrl.text.trim(),
      email: auth.user!.email ?? '',
      bio: _bioCtrl.text.trim(),
      city: _selectedCity ?? '',
      photoUrl: existing?.photoUrl,
      canTeach: _canTeach,
      wantToLearn: _wantToLearn,
      rating: existing?.rating ?? 0.0,
      sessionsCount: existing?.sessionsCount ?? 0,
      totalHours: existing?.totalHours ?? 0,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final ok = existing == null
        ? await userProv.createProfile(updated, photoFile: _photoFile)
        : await userProv.saveProfile(updated, photoFile: _photoFile);

    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<UserProvider>().isLoading;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo picker
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppTheme.primary.withOpacity(0.12),
                        backgroundImage: _photoBytes != null ? MemoryImage(_photoBytes!) : null,
                        child: _photoFile == null
                            ? const Icon(Icons.person, size: 48, color: AppTheme.primary)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: AppTheme.secondary, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => v!.trim().isNotEmpty ? null : 'Required',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio (optional)'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedCity,
                hint: const Text('Select City'),
                items: AppConstants.pakistaniCities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCity = v),
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 24),

              // Skills to teach
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Skills I Can Teach', style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: _addTeachSkill,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ]),
              if (_canTeach.isEmpty)
                const Text('No skills added yet.', style: TextStyle(color: AppTheme.textSecondary))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _canTeach.map((s) => SkillChip(
                    label: '${s.skill} • ${s.proficiency}',
                    proficiency: s.proficiency,
                    onDeleted: () => setState(() => _canTeach.remove(s)),
                  )).toList(),
                ),
              const SizedBox(height: 24),

              // Skills to learn
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Skills I Want to Learn', style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: _addLearnSkill,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ]),
              if (_wantToLearn.isEmpty)
                const Text('No skills added yet.', style: TextStyle(color: AppTheme.textSecondary))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _wantToLearn.map((s) => SkillChip(
                    label: s,
                    onDeleted: () => setState(() => _wantToLearn.remove(s)),
                  )).toList(),
                ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _save,
                child: isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Profile & Find Matches'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
