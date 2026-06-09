import 'package:google_sign_in/google_sign_in.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/api/exceptions.dart';

class GoogleSignInService {
  final GoogleSignIn _googleSignIn;
  Future<void>? _initializeFuture;

  GoogleSignInService({GoogleSignIn? googleSignIn})
      : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<String> authenticateAndGetIdToken() async {
    _ensureGoogleIdsConfigured();
    await _ensureInitialized();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw const ServerException(
        'Google Sign-In غير مدعوم على هذه المنصة الحالية.',
      );
    }

    try {
      await _googleSignIn.signOut();
    } catch (_) {}

    final account = await _googleSignIn.authenticate(
      scopeHint: const ['email', 'profile', 'openid'],
    );

    final idToken = account.authentication.idToken?.trim() ?? '';
    if (idToken.isEmpty) {
      throw const ServerException(
        'تعذر الحصول على رمز Google. تأكد من إعداد GOOGLE_SERVER_CLIENT_ID وتهيئة Google Sign-In.',
      );
    }

    return idToken;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  void _ensureGoogleIdsConfigured() {
    if (AppConfig.googleServerClientIdOrNull == null) {
      throw const ServerException(
        'Google Sign-In يحتاج GOOGLE_SERVER_CLIENT_ID. شغّل التطبيق مع --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_CLIENT_ID ثم اعمل إعادة تشغيل كاملة.',
      );
    }
  }

  Future<void> _ensureInitialized() {
    return _initializeFuture ??= _googleSignIn.initialize(
      clientId: AppConfig.googleClientIdOrNull,
      serverClientId: AppConfig.googleServerClientIdOrNull,
    );
  }
}
