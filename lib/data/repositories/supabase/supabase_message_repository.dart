import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [MessageRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseMessageRepository implements MessageRepository {
  SupabaseMessageRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<ChatThread>> threads(String userId) {
    // TODO(Maissa): implement with the messages and chat_reads tables (realtime for watchMessages).
    throw UnimplementedError('SupabaseMessageRepository.threads');
  }

  @override
  Stream<List<Message>> watchMessages(String taskId) {
    // TODO(Maissa): implement with the messages and chat_reads tables (realtime for watchMessages).
    throw UnimplementedError('SupabaseMessageRepository.watchMessages');
  }

  @override
  Future<Message> send({
    required String taskId,
    required String senderId,
    required String text,
  }) {
    // TODO(Maissa): implement with the messages and chat_reads tables (realtime for watchMessages).
    throw UnimplementedError('SupabaseMessageRepository.send');
  }

  @override
  Future<void> markThreadRead({
    required String taskId,
    required String userId,
  }) {
    // TODO(Maissa): implement with the messages and chat_reads tables (realtime for watchMessages).
    throw UnimplementedError('SupabaseMessageRepository.markThreadRead');
  }
}
