class Track {
  const Track({
    required this.id,
    required this.singerId,
    required this.title,
    required this.language,
    required this.status,
    required this.playsCount,
    required this.likesCount,
    required this.commentsCount,
    required this.artistName,
    this.description,
    this.publishedAt,
  });

  final String id;
  final String singerId;
  final String title;
  final String language;
  final String status;
  final int playsCount;
  final int likesCount;
  final int commentsCount;
  final String artistName;
  final String? description;
  final DateTime? publishedAt;

  factory Track.fromJson(Map<String, dynamic> j) {
    final singer = j['singer_profiles'];
    final artist = singer is Map<String, dynamic> ? (singer['artist_name'] as String? ?? '') : '';
    final published = j['published_at'] as String?;
    return Track(
      id: j['id'] as String,
      singerId: j['singer_id'] as String,
      title: j['title'] as String,
      language: j['language'] as String? ?? 'ar',
      status: j['status'] as String? ?? '',
      playsCount: (j['plays_count'] as num?)?.toInt() ?? 0,
      likesCount: (j['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (j['comments_count'] as num?)?.toInt() ?? 0,
      artistName: artist,
      description: j['description'] as String?,
      publishedAt: published == null ? null : DateTime.parse(published),
    );
  }
}

class SingerProfile {
  const SingerProfile({
    required this.userId,
    required this.artistName,
    required this.genres,
    required this.verified,
    required this.followersCount,
    required this.publishedCount,
    required this.totalPlays,
    this.bio,
    this.vocalStyle,
    this.username,
    this.country,
  });

  final String userId;
  final String artistName;
  final List<String> genres;
  final bool verified;
  final int followersCount;
  final int publishedCount;
  final int totalPlays;
  final String? bio;
  final String? vocalStyle;
  final String? username;
  final String? country;

  factory SingerProfile.fromJson(Map<String, dynamic> j) {
    final profile = j['profiles'];
    final p = profile is Map<String, dynamic> ? profile : const <String, dynamic>{};
    return SingerProfile(
      userId: j['user_id'] as String,
      artistName: j['artist_name'] as String,
      genres: (j['genres'] as List?)?.cast<String>() ?? const [],
      verified: j['verified'] as bool? ?? false,
      followersCount: (j['followers_count'] as num?)?.toInt() ?? 0,
      publishedCount: (j['published_count'] as num?)?.toInt() ?? 0,
      totalPlays: (j['total_plays'] as num?)?.toInt() ?? 0,
      bio: j['bio'] as String?,
      vocalStyle: j['vocal_style'] as String?,
      username: p['username'] as String?,
      country: p['country'] as String?,
    );
  }
}

class CommentItem {
  const CommentItem({required this.id, required this.body, required this.authorName, required this.createdAt});

  final String id;
  final String body;
  final String authorName;
  final DateTime createdAt;

  factory CommentItem.fromJson(Map<String, dynamic> j) {
    final profile = j['profiles'];
    final name = profile is Map<String, dynamic> ? (profile['full_name'] as String? ?? '') : '';
    return CommentItem(
      id: j['id'] as String,
      body: j['body'] as String,
      authorName: name,
      createdAt: DateTime.parse(j['created_at'] as String),
    );
  }
}
