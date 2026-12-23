import 'package:flutter_test/flutter_test.dart';
import 'package:sawt/features/notifications/domain/notification_item.dart';

void main() {
  test('maps every trigger type to its label key', () {
    expect(notificationKey('like'), 'notifLike');
    expect(notificationKey('comment'), 'notifComment');
    expect(notificationKey('follow'), 'notifFollow');
    expect(notificationKey('track_approved'), 'notifTrackApproved');
    expect(notificationKey('track_rejected'), 'notifTrackRejected');
    expect(notificationKey('track_hidden'), 'notifTrackHidden');
  });

  test('unknown types fall back to a generic label', () {
    expect(notificationKey('something_new'), 'notifGeneric');
  });

  test('parses rejection reason and read state from a row', () {
    final n = NotificationItem.fromJson({
      'id': 7,
      'type': 'track_rejected',
      'payload': {'track_id': 't1', 'reason': 'poor audio'},
      'read_at': null,
      'created_at': '2026-12-20T10:00:00Z',
    });
    expect(n.reason, 'poor audio');
    expect(n.isRead, isFalse);
  });
}
