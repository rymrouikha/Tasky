import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum NotificationsStatus { loading, loaded, failed }

class NotificationsState {
  const NotificationsState({
    this.status = NotificationsStatus.loading,
    this.notifications = const [],
    this.unreadCount = 0,
    this.failureCount = 0,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final int unreadCount;
  final int failureCount;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? notifications,
    int? unreadCount,
    int? failureCount,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// H5 "Notifications": the list for the signed-in user.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._notifications, {required this.userId})
    : super(const NotificationsState());

  final NotificationRepository _notifications;
  final String userId;

  Future<void> load() async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      final results = await Future.wait<Object>([
        _notifications.forUser(userId),
        _notifications.unreadCount(userId),
      ]);
      emit(
        NotificationsState(
          status: NotificationsStatus.loaded,
          notifications: results[0] as List<AppNotification>,
          unreadCount: results[1] as int,
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: NotificationsStatus.failed));
    }
  }

  Future<ReturnResult> markAllRead() async {
    if (state.unreadCount == 0) return const ReturnResult.success();
    try {
      await _notifications.markAllRead(userId);
      emit(
        state.copyWith(
          notifications: [
            for (final notification in state.notifications)
              notification.copyWith(isRead: true),
          ],
          unreadCount: 0,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(failureCount: state.failureCount + 1));
      return ReturnResult.failure(e.message);
    }
  }

  Future<ReturnResult> markRead(AppNotification notification) async {
    if (notification.isRead) return const ReturnResult.success();
    try {
      await _notifications.markRead(notification.id);
      emit(
        state.copyWith(
          notifications: [
            for (final item in state.notifications)
              item.id == notification.id ? item.copyWith(isRead: true) : item,
          ],
          unreadCount: state.unreadCount > 0 ? state.unreadCount - 1 : 0,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(failureCount: state.failureCount + 1));
      return ReturnResult.failure(e.message);
    }
  }
}
