import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models.dart';
import '../domain/query_utils.dart';

/// All client-side data access for discovery and interactions.
/// Visibility and ownership are enforced by RLS in the database, not here.
class DiscoveryRepository {
  DiscoveryRepository(this._client);

  final SupabaseClient _client;

  static const pageSize = 20;
  static const _trackColumns =
      'id,singer_id,title,description,language,status,plays_count,likes_count,'
      'comments_count,published_at,singer_profiles(artist_name)';

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const AuthException('Not signed in');
    return id;
  }

  Future<List<Track>> fetchFeed({required int offset, String search = '', bool popular = false}) async {
    final term = sanitizeSearchTerm(search);
    var query = _client
        .from('audio_tracks')
        .select(_trackColumns)
        .eq('status', 'approved')
        .eq('visibility', 'public');

    if (term.isNotEmpty) {
      final singerRows = await _client
          .from('singer_profiles')
          .select('user_id')
          .ilike('artist_name', '*$term*')
          .limit(50);
      final singerIds = (singerRows as List).map((r) => r['user_id'] as String).toList();
      query = query.or(buildFeedOrFilter(term, singerIds));
    }

    final ordered = popular
        ? query.order('likes_count', ascending: false).order('published_at', ascending: false)
        : query.order('published_at', ascending: false);
    final rows = await ordered.range(offset, offset + pageSize - 1);
    return (rows as List).map((r) => Track.fromJson(r as Map<String, dynamic>)).toList();
  }

  Future<List<Track>> fetchSingerTracks(String singerId) async {
    final rows = await _client
        .from('audio_tracks')
        .select(_trackColumns)
        .eq('singer_id', singerId)
        .eq('status', 'approved')
        .order('published_at', ascending: false)
        .limit(50);
    return (rows as List).map((r) => Track.fromJson(r as Map<String, dynamic>)).toList();
  }

  Future<Track> fetchTrack(String id) async {
    final row = await _client.from('audio_tracks').select(_trackColumns).eq('id', id).single();
    return Track.fromJson(row);
  }

  Future<SingerProfile> fetchSinger(String userId) async {
    final row = await _client
        .from('singer_profiles')
        .select('user_id,artist_name,bio,genres,vocal_style,verified,followers_count,'
            'published_count,total_plays,profiles(username,country)')
        .eq('user_id', userId)
        .single();
    return SingerProfile.fromJson(row);
  }

  Future<bool> isLiked(String trackId) async {
    final row = await _client
        .from('audio_likes').select('track_id').eq('track_id', trackId).eq('user_id', _uid).maybeSingle();
    return row != null;
  }

  Future<void> setLiked(String trackId, bool liked) async {
    if (liked) {
      await _client.from('audio_likes').insert({'track_id': trackId, 'user_id': _uid});
    } else {
      await _client.from('audio_likes').delete().eq('track_id', trackId).eq('user_id', _uid);
    }
  }

  Future<bool> isSaved(String trackId) async {
    final row = await _client
        .from('saved_tracks').select('track_id').eq('track_id', trackId).eq('user_id', _uid).maybeSingle();
    return row != null;
  }

  Future<void> setSaved(String trackId, bool saved) async {
    if (saved) {
      await _client.from('saved_tracks').insert({'track_id': trackId, 'user_id': _uid});
    } else {
      await _client.from('saved_tracks').delete().eq('track_id', trackId).eq('user_id', _uid);
    }
  }

  Future<bool> isFollowing(String singerId) async {
    final row = await _client
        .from('user_followers').select('followee_id')
        .eq('follower_id', _uid).eq('followee_id', singerId).maybeSingle();
    return row != null;
  }

  Future<void> setFollowing(String singerId, bool follow) async {
    if (follow) {
      await _client.from('user_followers').insert({'follower_id': _uid, 'followee_id': singerId});
    } else {
      await _client.from('user_followers').delete().eq('follower_id', _uid).eq('followee_id', singerId);
    }
  }

  Future<void> blockUser(String userId) async {
    await _client.from('user_blocks').insert({'blocker_id': _uid, 'blocked_id': userId});
  }

  Future<List<CommentItem>> fetchComments(String trackId) async {
    final rows = await _client
        .from('audio_comments')
        .select('id,body,created_at,profiles(full_name)')
        .eq('track_id', trackId)
        .eq('is_hidden', false)
        .order('created_at', ascending: true)
        .limit(100);
    return (rows as List).map((r) => CommentItem.fromJson(r as Map<String, dynamic>)).toList();
  }

  Future<void> addComment(String trackId, String body) async {
    await _client.from('audio_comments').insert({'track_id': trackId, 'user_id': _uid, 'body': body});
  }

  Future<void> reportTrack(String trackId, String reason, {String? details}) async {
    await _client.from('track_reports').insert({
      'track_id': trackId,
      'reporter_id': _uid,
      'reason': reason,
      'details': details,
    });
  }

  /// Returns a short-lived playback URL. The backend checks visibility again.
  Future<String> playbackUrl(String trackId) async {
    final res = await _client.functions.invoke('audio-playback-url', body: {'track_id': trackId});
    return (res.data as Map<String, dynamic>)['url'] as String;
  }
}
