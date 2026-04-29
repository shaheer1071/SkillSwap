import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/constants.dart';

class CallService {
  static final CallService _instance = CallService._();
  factory CallService() => _instance;
  CallService._();

  RtcEngine? _engine;
  bool _isMuted = false;
  bool _isVideoOff = false;
  int? _remoteUid;

  bool get isMuted => _isMuted;
  bool get isVideoOff => _isVideoOff;
  int? get remoteUid => _remoteUid;

  Future<void> initialize({
    required void Function(int uid) onUserJoined,
    required void Function(int uid) onUserLeft,
    required void Function() onJoined,
  }) async {
    await [Permission.microphone, Permission.camera].request();

    _engine = createAgoraRtcEngine();

    await _engine!.initialize(const RtcEngineContext(
      appId: AppConstants.agoraAppId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) => onJoined(),
      onUserJoined: (connection, uid, elapsed) {
        _remoteUid = uid;
        onUserJoined(uid);
      },
      onUserOffline: (connection, uid, reason) {
        _remoteUid = null;
        onUserLeft(uid);
      },
    ));

    await _engine!.enableVideo();
    await _engine!.startPreview();
  }

  Future<void> joinChannel(String channelId) async {
    await _engine!.joinChannel(
      token: '',
      channelId: channelId,
      uid: 0,
      options: const ChannelMediaOptions(
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  Future<void> leaveChannel() async {
    await _engine?.leaveChannel();
    await _engine?.stopPreview();
    await _engine?.release();
    _engine = null;
    _isMuted = false;
    _isVideoOff = false;
    _remoteUid = null;
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _engine?.muteLocalAudioStream(_isMuted);
  }

  Future<void> toggleVideo() async {
    _isVideoOff = !_isVideoOff;
    await _engine?.muteLocalVideoStream(_isVideoOff);
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  RtcEngine? get engine => _engine;
}
