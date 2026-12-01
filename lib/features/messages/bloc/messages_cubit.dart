import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum MessagesStatus { loading, loaded, failed }

class MessagesState {
  const MessagesState({
    this.status = MessagesStatus.loading,
    this.threads = const [],
    this.unreadCount = 0,
  });

  final MessagesStatus status;
  final List<ChatThread> threads;
  final int unreadCount;

  MessagesState copyWith({
    MessagesStatus? status,
    List<ChatThread>? threads,
    int? unreadCount,
  }) {
    return MessagesState(
      status: status ?? this.status,
      threads: threads ?? this.threads,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

/// M1 "Messages": one conversation per assigned task.
class MessagesCubit extends Cubit<MessagesState> {
  MessagesCubit(this._messages, {required this.userId})
    : super(const MessagesState());

  final MessageRepository _messages;
  final String userId;

  Future<void> load() async {
    emit(state.copyWith(status: MessagesStatus.loading));
    try {
      final threads = await _messages.threads(userId);
      emit(
        MessagesState(
          status: MessagesStatus.loaded,
          threads: threads,
          unreadCount: threads.fold(0, (sum, t) => sum + t.unreadCount),
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: MessagesStatus.failed));
    }
  }
}
