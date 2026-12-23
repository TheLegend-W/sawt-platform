/// Pure mapping from notification type to a localization key. No Flutter imports,
/// so it can be unit-tested directly.
String notificationKey(String type) {
  switch (type) {
    case 'like':
      return 'notifLike';
    case 'comment':
      return 'notifComment';
    case 'follow':
      return 'notifFollow';
    case 'track_approved':
      return 'notifTrackApproved';
    case 'track_rejected':
      return 'notifTrackRejected';
    case 'track_hidden':
      return 'notifTrackHidden';
    default:
      return 'notifGeneric';
  }
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.readAt,
  });

  final int id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  /// Rejection reason written by the admin, if this is a rejection notice.
  String? get reason => payload['reason'] as String?;

  factory NotificationItem.fromJson(Map<String, dynamic> j) {
    final read = j['read_at'] as String?;
    return NotificationItem(
      id: (j['id'] as num).toInt(),
      type: j['type'] as String,
      payload: (j['payload'] as Map?)?.cast<String, dynamic>() ?? const {},
      createdAt: DateTime.parse(j['created_at'] as String),
      readAt: read == null ? null : DateTime.parse(read),
    );
  }
}
