import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class AppointmentMeetingView extends StatefulWidget {
  const AppointmentMeetingView({
    super.key,
    required this.roomId,
    required this.userId,
    required this.userName,
  });

  final String roomId;
  final String userId;
  final String userName;

  @override
  State<AppointmentMeetingView> createState() => _AppointmentMeetingViewState();
}

class _AppointmentMeetingViewState extends State<AppointmentMeetingView> {
  @override
  Widget build(BuildContext context) {
    return _HostedJitsiMeeting(
      roomId: widget.roomId,
      userId: widget.userId,
      userName: widget.userName,
    );
  }
}

class _HostedJitsiMeeting extends StatefulWidget {
  const _HostedJitsiMeeting({
    required this.roomId,
    required this.userId,
    required this.userName,
  });

  final String roomId;
  final String userId;
  final String userName;

  @override
  State<_HostedJitsiMeeting> createState() => _HostedJitsiMeetingState();
}

class _HostedJitsiMeetingState extends State<_HostedJitsiMeeting> {
  static const Duration _loadTimeout = Duration(seconds: 12);

  late final WebViewController _controller;
  late final Uri _meetingUri;
  Timer? _loadTimer;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _meetingUri = _buildMeetingUri();
    _controller = _buildController();
    _startLoadTimeout();
    unawaited(_controller.loadRequest(_meetingUri));
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  Uri _buildMeetingUri() {
    final safeRoomId = widget.roomId.trim().replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '_',
    );
    final fragmentParameters = <String>[
      'config.prejoinPageEnabled=false',
      'config.startWithAudioMuted=false',
      'config.startWithVideoMuted=false',
      'interfaceConfig.DISABLE_JOIN_LEAVE_NOTIFICATIONS=true',
      'userInfo.displayName=${Uri.encodeComponent(widget.userName)}',
    ];

    return Uri.parse(
      'https://meet.jit.si/$safeRoomId#${fragmentParameters.join('&')}',
    );
  }

  WebViewController _buildController() {
    final controller = WebViewController.fromPlatformCreationParams(
      const PlatformWebViewControllerCreationParams(),
    );

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColor.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            _startLoadTimeout();
            if (!mounted) {
              return;
            }

            setState(() {
              _isLoading = true;
              _error = null;
            });
          },
          onPageFinished: (_) {
            _loadTimer?.cancel();
            if (!mounted) {
              return;
            }

            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            if (!mounted || error.isForMainFrame != true) {
              return;
            }

            _setError(
              'تعذر تحميل المقابلة داخل التطبيق. يمكنك إعادة المحاولة أو فتحها خارج التطبيق.',
            );
          },
          onHttpError: (_) {
            _setError(
              'خدمة المقابلة غير متاحة داخل التطبيق حالياً. افتح الجلسة خارج التطبيق.',
            );
          },
        ),
      )
      ..setOnConsoleMessage((message) {
        debugPrint('Jitsi console [${message.level.name}]: ${message.message}');

        final normalizedMessage = message.message.toLowerCase();
        final hasMediaFailure = normalizedMessage.contains('enumeratedevices') ||
            normalizedMessage.contains('getusermedia') ||
            normalizedMessage.contains('notallowederror') ||
            normalizedMessage.contains('notreadableerror') ||
            normalizedMessage.contains('unhandledpromiserejection');

        if (hasMediaFailure) {
          _setError(
            'الجهاز منع الكاميرا أو الميكروفون داخل التطبيق. افتح المقابلة خارج التطبيق لإكمال الجلسة.',
          );
        }
      });

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
      final androidController = controller.platform as AndroidWebViewController;
      androidController
        ..setMediaPlaybackRequiresUserGesture(false)
        ..setOnPlatformPermissionRequest((request) {
          request.grant();
        });
    }

    return controller;
  }

  void _startLoadTimeout() {
    _loadTimer?.cancel();
    _loadTimer = Timer(_loadTimeout, () {
      _setError(
        'استغرق فتح المقابلة وقتاً أطول من المتوقع. افتحها خارج التطبيق إذا استمر التعذر.',
      );
    });
  }

  void _setError(String message) {
    _loadTimer?.cancel();
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
      _error = message;
    });
  }

  Future<void> _retry() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    _startLoadTimeout();
    await _controller.loadRequest(_meetingUri);
  }

  Future<void> _openExternally() async {
    final didLaunch = await launchUrl(
      _meetingUri,
      mode: LaunchMode.externalApplication,
    );

    if (didLaunch || !mounted) {
      return;
    }

    _setError('تعذر فتح المقابلة خارج التطبيق على هذا الجهاز.');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(color: AppColor.primaryColor),
          ),
        PositionedDirectional(
          top: AppSpacing.sm,
          end: AppSpacing.sm,
          child: _MeetingExternalButton(onPressed: _openExternally),
        ),
        if (_error != null)
          ColoredBox(
            color: context.adaptiveSurface.withValues(alpha: 0.96),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.videocam_off_rounded,
                      color: context.adaptiveTextSecondary,
                      size: 34,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: 220,
                      child: OutlinedButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة داخل التطبيق'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: 220,
                      child: FilledButton.icon(
                        onPressed: _openExternally,
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('فتح المقابلة خارج التطبيق'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MeetingExternalButton extends StatelessWidget {
  const _MeetingExternalButton({
    required this.onPressed,
  });

  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: context.adaptiveTextPrimary,
                ),
                const SizedBox(width: 6),
                Text(
                  'فتح بالخارج',
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
