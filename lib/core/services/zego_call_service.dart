import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

class ZegoCallService {
  static const int appId = 2024566110;

  static const String appSign =
      '0a5db71a74d08c6f48c8bedb68b995df4e2f881be2999f0068cb1fca8f077349';

  static bool get hasValidConfiguration => configurationIssue == null;

  static String? get configurationIssue {
    final normalizedSign = appSign.trim();

    if (appId <= 0) {
      return 'missing-app-id';
    }

    if (normalizedSign.isEmpty) {
      return 'missing-app-sign';
    }

    if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(normalizedSign)) {
      return 'invalid-app-sign-format';
    }

    if (normalizedSign.length != 64) {
      return 'invalid-app-sign-length';
    }

    return null;
  }

  static ZegoUIKitPrebuiltCallConfig oneOnOneVideo() {
    return ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
      ..turnOnCameraWhenJoining = true
      ..turnOnMicrophoneWhenJoining = true
      ..useSpeakerWhenJoining = true;
  }
}
