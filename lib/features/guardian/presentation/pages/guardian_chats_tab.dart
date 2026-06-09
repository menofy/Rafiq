import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/presentation/controllers/chats_realtime_controller.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_state.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/chat_preview_mapper.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_chat_conversation_page.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianChatsTab extends StatefulWidget {
  const GuardianChatsTab({super.key});

  @override
  State<GuardianChatsTab> createState() => _GuardianChatsTabState();
}

class _GuardianChatsTabState extends State<GuardianChatsTab>
    with AutomaticKeepAliveClientMixin {
  late final AuthStorage _authStorage = sl<AuthStorage>();
  late final SignalRService _signalRService = sl<SignalRService>();

  ChatsRealtimeController? _realtimeController;

  @override
  bool get wantKeepAlive => true;

  void _initSignalRIfNeeded(
    GuardianChatsCubit cubit,
    GuardianChatsLoaded state,
  ) {
    final controller = _realtimeController ??= ChatsRealtimeController(
      authStorage: _authStorage,
      signalRService: _signalRService,
      cubit: cubit,
      isMounted: () => mounted,
    );
    controller.initialize(state);
  }

  @override
  void dispose() {
    _realtimeController?.dispose();
    super.dispose();
  }

  List<GuardianChatPreview> _visiblePreviews(GuardianChatsLoaded state) {
    final selectedChildId = state.selectedChildId?.trim();
    final previews = selectedChildId == null || selectedChildId.isEmpty
        ? List<GuardianChatPreview>.of(state.previews)
        : state.previews
            .where((preview) => preview.child.id == selectedChildId)
            .toList(growable: false);
    _sortPreviews(previews);
    return previews;
  }

  void _sortPreviews(List<GuardianChatPreview> previews) {
    previews.sort((a, b) {
      final aTime =
          a.lastMessage?.sentAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.lastMessage?.sentAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
  }

  List<Widget> _buildChatsList(
    BuildContext context,
    GuardianChatsLoaded state,
  ) {
    final previews = _visiblePreviews(state);

    if (previews.isEmpty) {
      return [
        const GuardianEmptyStateWidget(
          title: 'لا توجد محادثات بعد',
          subtitle: 'سيتم إنشاء غرفة دردشة لكل طفل تلقائيًا.',
          icon: Icons.chat_bubble_outline_rounded,
        ),
      ];
    }

    return previews.map((preview) {
      final mapped = ChatPreviewMapper.map(preview, state);

      return GuardianChatListItem(
        item: mapped,
        onTap: () {
          final specialistProfileId = preview.child.specialistProfileId ?? '';
          if (specialistProfileId.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('لم يتم ربط أخصائي لهذا الطفل بعد'),
              ),
            );
            return;
          }

          final specialist = state.directory.byProfileId[specialistProfileId];
          final resolvedSpecialistUserId =
              state.resolvedSpecialistUserIds[specialistProfileId] ??
                  specialist?.userId ??
                  '';

          final cubit = context.read<GuardianChatsCubit>();

          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (_) => GuardianChatConversationPage(
                childId: preview.child.id,
                childName: preview.child.fullName,
                specialistUserId: resolvedSpecialistUserId,
              ),
            ),
          )
              .then((_) {
            if (!mounted) return;
            cubit.loadData();
          });
        },
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocProvider(
      create: (_) => sl<GuardianChatsCubit>()..loadData(),
      child: BlocConsumer<GuardianChatsCubit, GuardianChatsState>(
        listener: (context, state) {
          if (state is GuardianChatsLoaded) {
            _initSignalRIfNeeded(context.read<GuardianChatsCubit>(), state);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await context.read<GuardianChatsCubit>().loadData();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: [
                  const GuardianTopBar(title: 'الدردشة'),
                  const SizedBox(height: 12),
                  const GuardianSearchField(hint: 'ابحث عن محادثة'),
                  const SizedBox(height: 16),
                  if (state is GuardianChatsInitial ||
                      state is GuardianChatsLoading)
                    const GuardianLoadingStateWidget()
                  else if (state is GuardianChatsError)
                    GuardianErrorStateWidget(
                      title: 'لا توجد محادثات متصلة حاليًا',
                      subtitle: 'سيتم عرض الرسائل فور تشغيل خادم الدردشة.',
                      onRetry: () =>
                          context.read<GuardianChatsCubit>().loadData(),
                    )
                  else if (state is GuardianChatsLoaded)
                    ..._buildChatsList(context, state),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
