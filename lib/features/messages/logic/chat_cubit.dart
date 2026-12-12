import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum ChatStatus { loading, ready, failed }

class ChatState {
  const ChatState({
    this.status = ChatStatus.loading,
    this.details,
    this.messages = const [],
    this.sending = false,
    this.sentCount = 0,
    this.failureCount = 0,
  });

  final ChatStatus status;
  final TaskDetails? details;
  final List<Message> messages;
  final bool sending;
  final int sentCount;
  final int failureCount;

  Task? get task => details?.task;

  /// Only an assigned task accepts new messages. Completed or cancelled
  /// conversations stay readable.
  bool get canSend => task?.status == TaskStatus.assigned;

  ChatState copyWith({
    ChatStatus? status,
    TaskDetails? details,
    List<Message>? messages,
    bool? sending,
    int? sentCount,
    int? failureCount,
  }) {
    return ChatState(
      status: status ?? this.status,
      details: details ?? this.details,
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      sentCount: sentCount ?? this.sentCount,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// M2 "Chat": the live conversation of one task.
class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repos, {required this.taskId, required this.viewerId})
    : super(const ChatState());

  final AppRepositories _repos;
  final String taskId;
  final String viewerId;

  StreamSubscription<List<Message>>? _subscription;

  Future<void> load() async {
    emit(ChatState(details: state.details));
    try {
      final details = await _repos.tasks.details(
        taskId: taskId,
        viewerId: viewerId,
      );
      await _repos.messages.markThreadRead(taskId: taskId, userId: viewerId);

      await _subscription?.cancel();
      _subscription = _repos.messages.watchMessages(taskId).listen((messages) {
        emit(
          state.copyWith(
            status: ChatStatus.ready,
            details: details,
            messages: messages,
          ),
        );
        unawaited(
          _repos.messages.markThreadRead(taskId: taskId, userId: viewerId),
        );
      });
      emit(state.copyWith(status: ChatStatus.ready, details: details));
    } on RepositoryException {
      emit(state.copyWith(status: ChatStatus.failed));
    }
  }

  Future<ReturnResult> send(String text) async {
    if (state.sending || !state.canSend) {
      return const ReturnResult.failure('Cannot send now.');
    }
    final clean = text.trim();
    if (clean.isEmpty) return const ReturnResult.failure('Empty message.');

    emit(state.copyWith(sending: true));
    try {
      await _repos.messages.send(
        taskId: taskId,
        senderId: viewerId,
        text: clean,
      );
      emit(state.copyWith(sending: false, sentCount: state.sentCount + 1));
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(
        state.copyWith(sending: false, failureCount: state.failureCount + 1),
      );
      return ReturnResult.failure(e.message);
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
