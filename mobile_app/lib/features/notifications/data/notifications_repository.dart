import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/notification_item.dart';

/// Reads the signed-in user's notifications. RLS limits rows to the current user,
/// and the only column that can be updated is read_at.
class NotificationsRepository {
  NotificationsRepository(this._client);

  final SupabaseClient _client;

  static const pageSize = 30;

  Future<List<NotificationItem>> fetch({required int offset}) async {
    final rows = await _client
        .from('notifications')
        .select('id,type,payload,read_at,created_at')
        .order('created_at', ascending: false)
        .range(offset, offset + pageSize - 1);
    return (rows as List)
        .map((r) => NotificationItem.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<int> unreadCount() async {
    final res = await _client
        .from('notifications')
        .select('id')
        .isFilter('read_at', null)
        .count(CountOption.exact);
    return res.count;
  }

  Future<void> markRead(int id) async {
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .isFilter('read_at', null);
  }
}
