import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../services/call_service.dart';
import '../../utils/app_theme.dart';

class CallScreen extends StatefulWidget {
  final String channelId;
  final String partnerName;
  final String? partnerPhoto;

  const CallScreen({
    super.key,
    required this.channelId,
    required this.partnerName,
    this.partnerPhoto,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final _callService = CallService();
  bool _joined = false;
  bool _remoteJoined = false;
  bool _isMuted = false;
  bool _isVideoOff = false;
  int _seconds = 0;
  late final _timer = Stream.periodic(const Duration(seconds: 1));

  @override
  void initState() {
    super.initState();
    _initCall();
  }

  Future<void> _initCall() async {
    await _callService.initialize(
      onJoined: () => setState(() => _joined = true),
      onUserJoined: (_) => setState(() => _remoteJoined = true),
      onUserLeft: (_) => setState(() => _remoteJoined = false),
    );
    await _callService.joinChannel(widget.channelId);
    _timer.listen((_) {
      if (mounted && _joined) setState(() => _seconds++);
    });
  }

  Future<void> _endCall() async {
    await _callService.leaveChannel();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _callService.leaveChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // Remote video (full screen)
          if (_remoteJoined && _callService.engine != null)
            Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: _callService.engine!,
                  canvas: VideoCanvas(uid: _callService.remoteUid ?? 0),
                  connection: RtcConnection(channelId: widget.channelId),
                ),
              ),
            )
          else
            _WaitingOverlay(
              partnerName: widget.partnerName,
              partnerPhoto: widget.partnerPhoto,
              joined: _joined,
            ),

          // Local video (picture-in-picture)
          if (_joined && !_isVideoOff && _callService.engine != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              right: 20,
              child: Container(
                width: 110,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(80),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: _callService.engine!,
                      canvas: const VideoCanvas(uid: 0),
                    ),
                  ),
                ),
              ),
            ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 16, 20, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withAlpha(180), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.partnerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _joined
                            ? (_remoteJoined
                                ? _formatDuration(_seconds)
                                : 'Calling...')
                            : 'Connecting...',
                        style: TextStyle(
                          color: _remoteJoined
                              ? AppTheme.success
                              : Colors.white.withAlpha(160),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  32, 24, 32, MediaQuery.of(context).padding.bottom + 28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withAlpha(200)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ControlButton(
                    icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                    label: _isMuted ? 'Unmute' : 'Mute',
                    color: _isMuted ? AppTheme.error : Colors.white,
                    bgColor: _isMuted
                        ? AppTheme.error.withAlpha(30)
                        : Colors.white.withAlpha(25),
                    onTap: () async {
                      await _callService.toggleMute();
                      setState(() => _isMuted = _callService.isMuted);
                    },
                  ),
                  _ControlButton(
                    icon: Icons.call_end_rounded,
                    label: 'End',
                    color: Colors.white,
                    bgColor: AppTheme.error,
                    size: 64,
                    onTap: _endCall,
                  ),
                  _ControlButton(
                    icon: _isVideoOff
                        ? Icons.videocam_off_rounded
                        : Icons.videocam_rounded,
                    label: _isVideoOff ? 'Start Video' : 'Stop Video',
                    color: _isVideoOff ? AppTheme.error : Colors.white,
                    bgColor: _isVideoOff
                        ? AppTheme.error.withAlpha(30)
                        : Colors.white.withAlpha(25),
                    onTap: () async {
                      await _callService.toggleVideo();
                      setState(() => _isVideoOff = _callService.isVideoOff);
                    },
                  ),
                  _ControlButton(
                    icon: Icons.flip_camera_ios_rounded,
                    label: 'Flip',
                    color: Colors.white,
                    bgColor: Colors.white.withAlpha(25),
                    onTap: () => _callService.switchCamera(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _WaitingOverlay extends StatelessWidget {
  final String partnerName;
  final String? partnerPhoto;
  final bool joined;

  const _WaitingOverlay({
    required this.partnerName,
    this.partnerPhoto,
    required this.joined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withAlpha(80), width: 3),
                gradient: AppTheme.primaryGradient,
              ),
              child: partnerPhoto != null
                  ? ClipOval(
                      child: Image.network(partnerPhoto!, fit: BoxFit.cover))
                  : Center(
                      child: Text(
                        partnerName.isNotEmpty
                            ? partnerName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            fontSize: 44,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            Text(partnerName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              joined ? 'Waiting for ${partnerName.split(' ').first}...' : 'Connecting...',
              style: TextStyle(
                  color: Colors.white.withAlpha(160), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final double size;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    this.size = 52,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: size * 0.45),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
