import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Event emitted when a new message is received via SignalR
class MessageReceivedEvent extends Equatable {
  final String messageId;
  final String childId;
  final String senderId;
  final String content;
  final DateTime sentAtUtc;

  const MessageReceivedEvent({
    required this.messageId,
    required this.childId,
    required this.senderId,
    required this.content,
    required this.sentAtUtc,
  });

  @override
  List<Object> get props => [messageId, childId, senderId, content, sentAtUtc];
}

/// Event emitted when a session is analyzed via SignalR
class SessionAnalyzedEvent extends Equatable {
  final String sessionId;
  final String childId;
  final double completionPercentage;
  final List<String> analysis;
  final DateTime analyzedAtUtc;

  const SessionAnalyzedEvent({
    required this.sessionId,
    required this.childId,
    required this.completionPercentage,
    required this.analysis,
    required this.analyzedAtUtc,
  });

  @override
  List<Object> get props =>
      [sessionId, childId, completionPercentage, analysis, analyzedAtUtc];
}

/// Cubit for managing real-time event stream
class RealTimeEventsCubit extends Cubit<RealTimeEventsState> {
  RealTimeEventsCubit() : super(const RealTimeEventsState());

  /// Handle incoming message from SignalR
  void onMessageReceived(MessageReceivedEvent event) {
    emit(state.copyWith(
      lastMessage: event,
      messageUpdated: true,
    ));
  }

  /// Handle session analyzed from SignalR
  void onSessionAnalyzed(SessionAnalyzedEvent event) {
    emit(state.copyWith(
      lastSessionAnalysis: event,
      sessionUpdated: true,
    ));
  }

  /// Clear message update flag
  void clearMessageUpdated() {
    emit(state.copyWith(messageUpdated: false));
  }

  /// Clear session update flag
  void clearSessionUpdated() {
    emit(state.copyWith(sessionUpdated: false));
  }
}

/// State for RealTimeEventsCubit
class RealTimeEventsState extends Equatable {
  final MessageReceivedEvent? lastMessage;
  final SessionAnalyzedEvent? lastSessionAnalysis;
  final bool messageUpdated;
  final bool sessionUpdated;

  const RealTimeEventsState({
    this.lastMessage,
    this.lastSessionAnalysis,
    this.messageUpdated = false,
    this.sessionUpdated = false,
  });

  RealTimeEventsState copyWith({
    MessageReceivedEvent? lastMessage,
    SessionAnalyzedEvent? lastSessionAnalysis,
    bool? messageUpdated,
    bool? sessionUpdated,
  }) {
    return RealTimeEventsState(
      lastMessage: lastMessage ?? this.lastMessage,
      lastSessionAnalysis: lastSessionAnalysis ?? this.lastSessionAnalysis,
      messageUpdated: messageUpdated ?? this.messageUpdated,
      sessionUpdated: sessionUpdated ?? this.sessionUpdated,
    );
  }

  @override
  List<Object?> get props =>
      [lastMessage, lastSessionAnalysis, messageUpdated, sessionUpdated];
}
