import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/media/media.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/mappers/media_library_mapper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/media_library_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/upload_progress_overlay.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';

class MediaLibraryPage extends StatefulWidget {
  const MediaLibraryPage({super.key});

  @override
  State<MediaLibraryPage> createState() => _MediaLibraryPageState();
}

class _MediaLibraryPageState extends State<MediaLibraryPage> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  List<Media> _media = const [];
  double? _uploadProgress;

  bool get _isAdmin {
    final role = context.read<AuthCubit>().state.session?.role;
    return role == AuthRole.admin;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (!_isAdmin) {
        _media = const [];
      } else if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _media = _fallbackMedia;
      } else {
        final result = await sl<MediaService>()
            .getPagedMedia(pageNumber: 1, pageSize: 100);
        _media = result.items;
      }
    } on ApiError catch (error) {
      _error = error.getDisplayMessage();
    } catch (_) {
      _error = 'تعذر تحميل مكتبة الوسائط حاليًا.';
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _uploadExerciseDemoVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);

    if (file == null || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _uploadProgress = 0;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _media = [
          Media(
            id: 'media_${DateTime.now().millisecondsSinceEpoch}',
            url:
                'https://images.unsplash.com/photo-1552664730-d307ca884978?w=1200',
            thumbnailUrl: null,
            publicId: 'mock_public_id',
            description: 'Exercise demo upload',
            category: MediaCategory.exerciseDemo,
            uploadedByUserId: 'admin_local',
            childId: null,
            uploadedAt: DateTime.now().toUtc(),
            isDeleted: false,
          ),
          ..._media,
        ];
      } else {
        await sl<MediaService>().uploadVideo(
          file: File(file.path),
          category: MediaCategory.exerciseDemo,
          description: 'Exercise Demo',
          onProgress: (sent, total) {
            if (!mounted || total <= 0) {
              return;
            }
            setState(() {
              _uploadProgress = sent / total;
            });
          },
        );
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم رفع الفيديو بنجاح.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر رفع الملف حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
      _uploadProgress = null;
    });
  }

  Future<void> _deleteMedia(Media item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الوسيط'),
        content: Text('هل تريد حذف الوسيط ${item.id}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _media = _media.where((entry) => entry.id != item.id).toList();
      } else {
        await sl<MediaService>().deleteMedia(mediaId: item.id);
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الوسيط.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حذف الوسيط حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('مكتبة الوسائط'),
          actions: [
            IconButton(
              onPressed: _isLoading ? null : _loadData,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'تحديث',
            ),
          ],
        ),
        floatingActionButton: _isAdmin
            ? FloatingActionButton.extended(
                onPressed: _isSubmitting ? null : _uploadExerciseDemoVideo,
                backgroundColor: AppColor.primaryColor,
                foregroundColor: AppColor.white,
                icon: const Icon(Icons.upload_rounded),
                label: const Text('رفع فيديو تمرين'),
              )
            : null,
        body: Stack(
          children: [
            if (!_isAdmin)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppErrorState(
                  title: 'صلاحية غير كافية',
                  subtitle: 'هذه الصفحة متاحة لمسؤول النظام فقط.',
                  actionLabel: 'رجوع',
                ),
              )
            else if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 3),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppErrorState(
                  title: 'تعذر تحميل مكتبة الوسائط',
                  subtitle: _error!,
                  onAction: _loadData,
                ),
              )
            else if (_media.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppEmptyState(
                  title: 'لا توجد وسائط بعد',
                  subtitle: 'استخدم زر الرفع لإضافة أول وسيط.',
                  icon: Icons.perm_media_outlined,
                ),
              )
            else
              RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  itemCount: _media.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = _media[index];
                    final vm = MediaLibraryMapper.buildViewModel(item);

                    return MediaLibraryCard(
                      item: item,
                      vm: vm,
                      isSubmitting: _isSubmitting,
                      onDelete: () => _deleteMedia(item),
                      onOpen: () {},
                    );
                  },
                ),
              ),
            if (_uploadProgress != null)
              UploadProgressOverlay(progress: _uploadProgress!),
            if (_isSubmitting)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.08),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final List<Media> _fallbackMedia = [
  Media(
    id: '90',
    url: 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=1200',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400',
    publicId: 'media_90',
    description: 'Exercise Demo - Balance',
    category: MediaCategory.exerciseDemo,
    uploadedByUserId: 'admin_1',
    childId: null,
    uploadedAt: DateTime.utc(2026, 3, 14),
    isDeleted: false,
  ),
  Media(
    id: '91',
    url: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1f?w=1200',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1576091160399-112ba8d25d1f?w=400',
    publicId: 'media_91',
    description: 'Report File Snapshot',
    category: MediaCategory.reportFile,
    uploadedByUserId: 'admin_1',
    childId: '2',
    uploadedAt: DateTime.utc(2026, 3, 12),
    isDeleted: false,
  ),
  Media(
    id: '92',
    url: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=1200',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400',
    publicId: 'media_92',
    description: 'Session Video',
    category: MediaCategory.sessionVideo,
    uploadedByUserId: 'parent_2',
    childId: '1',
    uploadedAt: DateTime.utc(2026, 3, 10),
    isDeleted: false,
  ),
];
