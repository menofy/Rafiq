import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';

class ChildProfileAvatar extends StatefulWidget {
  const ChildProfileAvatar({
    super.key,
    required this.childId,
    required this.childName,
    this.size = 56,
    this.circular = true,
    this.borderRadius = 20,
    this.showFrame = true,
  });

  static void evictCacheFor(String childId) {
    _ChildProfileAvatarState.evictCacheFor(childId);
  }

  final String childId;
  final String childName;
  final double size;
  final bool circular;
  final double borderRadius;
  final bool showFrame;

  @override
  State<ChildProfileAvatar> createState() => _ChildProfileAvatarState();
}

class _ChildProfileAvatarState extends State<ChildProfileAvatar> {
  static final Map<String, String?> _resolvedUrlCache = <String, String?>{};
  static final Map<String, Future<String?>> _pendingLoads =
      <String, Future<String?>>{};
  static final Map<String, ValueNotifier<int>> _revisionNotifiers =
      <String, ValueNotifier<int>>{};

  late Future<String?> _imageUrlFuture;
  late ValueNotifier<int> _revisionNotifier;
  int _observedRevision = 0;

  @override
  void initState() {
    super.initState();
    _revisionNotifier = _revisionNotifierFor(widget.childId);
    _observedRevision = _revisionNotifier.value;
    _imageUrlFuture = _resolveImageUrl(widget.childId);
  }

  @override
  void didUpdateWidget(covariant ChildProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.childId != widget.childId) {
      _revisionNotifier = _revisionNotifierFor(widget.childId);
      _observedRevision = _revisionNotifier.value;
      _imageUrlFuture = _resolveImageUrl(widget.childId);
    }
  }

  static void evictCacheFor(String childId) {
    final normalizedChildId = childId.trim();
    if (normalizedChildId.isEmpty) {
      return;
    }

    _resolvedUrlCache.remove(normalizedChildId);
    _pendingLoads.remove(normalizedChildId);
    _revisionNotifierFor(normalizedChildId).value++;
  }

  static ValueNotifier<int> _revisionNotifierFor(String childId) {
    final normalizedChildId = childId.trim();
    return _revisionNotifiers.putIfAbsent(
      normalizedChildId,
      () => ValueNotifier<int>(0),
    );
  }

  Future<String?> _resolveImageUrl(String childId) {
    final normalizedChildId = childId.trim();
    if (normalizedChildId.isEmpty ||
        AppConstants.useMockAuth ||
        !AppConfig.isApiConfigured) {
      return Future<String?>.value(null);
    }

    if (_resolvedUrlCache.containsKey(normalizedChildId)) {
      return Future<String?>.value(_resolvedUrlCache[normalizedChildId]);
    }

    final existing = _pendingLoads[normalizedChildId];
    if (existing != null) {
      return existing;
    }

    final future = _loadChildImageUrl(normalizedChildId);
    _pendingLoads[normalizedChildId] = future;
    return future;
  }

  Future<String?> _loadChildImageUrl(String childId) async {
    try {
      final response =
          await sl<ProfileImagesService>().getChildProfileImage(childId: childId);
      final resolvedUrl = response.thumbnailUrl?.trim().isNotEmpty == true
          ? response.thumbnailUrl!.trim()
          : response.url.trim();
      final url = resolvedUrl.isEmpty ? null : resolvedUrl;
      _resolvedUrlCache[childId] = url;
      return url;
    } on ApiError catch (error) {
      if (error.status == 404) {
        _resolvedUrlCache[childId] = null;
        return null;
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      _pendingLoads.remove(childId);
    }
  }

  ImageProvider<Object>? _resolveImageProvider(String? value) {
    final url = value?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url);
    }

    final file = File(url);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return null;
  }

  String _fallbackLetter() {
    final trimmed = widget.childName.trim();
    if (trimmed.isEmpty) {
      return 'ط';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  Widget _buildFallback() {
    final letterSize = (widget.size * 0.34).clamp(16.0, 28.0).toDouble();

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF8CE6DE),
            Color(0xFF3DBBB0),
            Color(0xFF169B9D),
          ],
        ),
      ),
      child: Center(
        child: Text(
          _fallbackLetter(),
          style: TextStyle(
            color: Colors.white,
            fontSize: letterSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSurface(ImageProvider<Object>? imageProvider) {
    final framePadding =
        widget.showFrame ? (widget.size * 0.06).clamp(2.5, 4.0).toDouble() : 0.0;
    final outerRadius = widget.circular
        ? widget.size / 2
        : widget.borderRadius.clamp(0, 9999).toDouble();
    final innerRadius = widget.circular
        ? (widget.size / 2) - framePadding
        : widget.borderRadius - framePadding;

    final content = imageProvider == null
        ? _buildFallback()
        : Image(
            image: imageProvider,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallback(),
          );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.all(framePadding),
        decoration: BoxDecoration(
          shape: widget.circular ? BoxShape.circle : BoxShape.rectangle,
          borderRadius:
              widget.circular ? null : BorderRadius.circular(outerRadius),
          gradient: widget.showFrame
              ? const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFFFFE5A8),
                    Color(0xFFB6F0EC),
                    Color(0xFF169B9D),
                  ],
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF169B9D).withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(innerRadius.clamp(0, 9999)),
          child: ColoredBox(
            color: const Color(0xFFF1FBFA),
            child: content,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _revisionNotifier,
      builder: (context, revision, _) {
        if (revision != _observedRevision) {
          _observedRevision = revision;
          _imageUrlFuture = _resolveImageUrl(widget.childId);
        }

        return FutureBuilder<String?>(
          future: _imageUrlFuture,
          initialData: _resolvedUrlCache[widget.childId.trim()],
          builder: (context, snapshot) {
            return _buildAvatarSurface(_resolveImageProvider(snapshot.data));
          },
        );
      },
    );
  }
}
