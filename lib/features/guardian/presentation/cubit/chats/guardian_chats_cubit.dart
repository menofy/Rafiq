import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_state.dart';

class GuardianChatsCubit extends Cubit<GuardianChatsState> {
  final GuardianRepository _repository;

  GuardianChatsCubit({
    required GuardianRepository repository,
  })  : _repository = repository,
        super(GuardianChatsInitial());

  Future<void> loadData() async {
    emit(GuardianChatsLoading());
    try {
      final children = await _repository.getChildren();
      final chatData = await _repository.getChatData(children);

      final selectedChildId = children.length == 1 ? children.first.id : null;

      emit(GuardianChatsLoaded(
        children: chatData.children,
        directory: chatData.directory,
        previews: chatData.previews,
        resolvedSpecialistUserIds: chatData.resolvedSpecialistUserIds,
        selectedChildId: selectedChildId,
      ));
    } catch (_) {
      emit(GuardianChatsError());
    }
  }

  void selectChild(String? childId) {
    final current = state;
    if (current is! GuardianChatsLoaded) return;
    emit(current.copyWith(
      selectedChildId: childId,
      clearSelectedChild: childId == null,
    ));
  }

  void updatePreviews(List<GuardianChatPreview> previews) {
    final current = state;
    if (current is! GuardianChatsLoaded) return;
    emit(current.copyWith(previews: previews));
  }
}
