import 'package:supabase_flutter/supabase_flutter.dart';

/// Every method here relies on RLS or on an admin RPC that re-checks is_admin().
/// The client-side admin check only decides what to show; the database decides what is allowed.
class AdminRepository {
  AdminRepository(this._c);

  final SupabaseClient _c;

  static String sanitize(String raw) => raw.replaceAll(RegExp(r'[,()*%\\"\n\r\t]'), ' ').trim();

  Future<bool> isAdmin() async {
    if (_c.auth.currentUser == null) return false;
    final row = await _c
        .from('user_roles')
        .select('role')
        .eq('user_id', _c.auth.currentUser!.id)
        .eq('role', 'admin')
        .maybeSingle();
    return row != null;
  }

  Future<Map<String, int>> overview() async {
    final pending = await _c.from('audio_tracks').select('id').eq('status', 'pending_review').count(CountOption.exact);
    final approved = await _c.from('audio_tracks').select('id').eq('status', 'approved').count(CountOption.exact);
    final users = await _c.from('profiles').select('id').count(CountOption.exact);
    final openReports = await _c.from('track_reports').select('id').eq('status', 'open').count(CountOption.exact);
    return {
      'pending': pending.count,
      'approved': approved.count,
      'users': users.count,
      'openReports': openReports.count,
    };
  }

  Future<List<Map<String, dynamic>>> reviewQueue() async {
    final rows = await _c
        .from('moderation_queue')
        .select('track_id, created_at, audio_tracks(id, title, singer_id, singer_profiles(artist_name))')
        .isFilter('closed_at', null)
        .order('created_at', ascending: true)
        .limit(50);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<String> previewUrl(String trackId) async {
    final res = await _c.functions.invoke('audio-playback-url', body: {'track_id': trackId});
    return (res.data as Map<String, dynamic>)['url'] as String;
  }

  Future<void> reviewTrack(String trackId, String action, {String? reason}) async {
    await _c.rpc('admin_review_track', params: {
      'p_track': trackId,
      'p_action': action,
      'p_reason': reason,
    });
  }

  Future<List<Map<String, dynamic>>> searchUsers(String term) async {
    final clean = sanitize(term);
    var q = _c.from('profiles').select('id, username, full_name, user_type, is_suspended');
    if (clean.isNotEmpty) q = q.ilike('username', '*$clean*');
    final rows = await q.order('created_at', ascending: false).limit(50);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<void> setSuspended(String userId, bool suspended, {String? reason}) async {
    await _c.rpc('admin_set_suspended', params: {
      'p_user': userId,
      'p_suspended': suspended,
      'p_reason': reason,
    });
  }

  Future<void> setTrackLimit(String singerId, int? limit) async {
    await _c.rpc('admin_set_track_limit', params: {'p_singer': singerId, 'p_limit': limit});
  }

  Future<void> setVerified(String singerId, bool verified) async {
    await _c.rpc('admin_set_verified', params: {'p_singer': singerId, 'p_verified': verified});
  }

  Future<List<Map<String, dynamic>>> categories() async {
    final rows = await _c.from('music_categories').select().order('sort_order');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<void> addCategory({
    required String slug,
    required String nameAr,
    required String nameEn,
    required int sortOrder,
  }) async {
    await _c.from('music_categories').insert({
      'slug': slug,
      'name_ar': nameAr,
      'name_en': nameEn,
      'sort_order': sortOrder,
    });
  }

  Future<void> setCategoryActive(String id, bool active) async {
    await _c.from('music_categories').update({'is_active': active}).eq('id', id);
  }

  Future<Map<String, dynamic>> settings() async {
    final rows = await _c.from('platform_settings').select('key, value');
    return {for (final r in (rows as List)) r['key'] as String: r['value']};
  }

  Future<void> setSetting(String key, dynamic value) async {
    await _c.rpc('admin_set_setting', params: {'p_key': key, 'p_value': value});
  }

  Future<List<Map<String, dynamic>>> openReports() async {
    final rows = await _c
        .from('track_reports')
        .select('id, reason, details, status, created_at, track_id, audio_tracks(title)')
        .eq('status', 'open')
        .order('created_at', ascending: false)
        .limit(50);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<void> setReportStatus(String id, String status) async {
    await _c.from('track_reports').update({'status': status}).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> auditLog() async {
    final rows = await _c
        .from('admin_actions')
        .select()
        .order('created_at', ascending: false)
        .limit(100);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> stats({int days = 7}) async {
    final res = await _c.rpc('admin_stats', params: {'p_days': days});
    return (res as Map).cast<String, dynamic>();
  }
}
