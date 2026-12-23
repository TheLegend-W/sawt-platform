import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/notifications_repository.dart';
import '../domain/notification_item.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsRepository _repo = NotificationsRepository(Supabase.instance.client);
  final List<NotificationItem> _items = [];
  final _scroll = ScrollController();
  bool _loading = false;
  bool _hasMore = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.hasClients && _scroll.position.extentAfter < 200) _loadMore();
    });
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _hasMore = true;
      _failed = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final page = await _repo.fetch(offset: _items.length);
      if (!mounted) return;
      setState(() {
        _items.addAll(page);
        _hasMore = page.length == NotificationsRepository.pageSize;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(NotificationItem n) async {
    if (!n.isRead) {
      try {
        await _repo.markRead(n.id);
        final index = _items.indexWhere((x) => x.id == n.id);
        if (mounted && index >= 0) {
          setState(() => _items[index] = NotificationItem(
                id: n.id,
                type: n.type,
                payload: n.payload,
                createdAt: n.createdAt,
                readAt: DateTime.now(),
              ));
        }
      } catch (_) {}
    }
    final trackId = n.payload['track_id'] as String?;
    if (trackId != null && mounted) {
      context.push(AppRoutes.trackPath(trackId));
    }
  }

  String _text(AppLocalizations t, NotificationItem n) {
    final base = _labelFor(t, n.type);
    if (n.type == 'track_rejected' && n.reason != null && n.reason!.isNotEmpty) {
      return '$base: ${n.reason}';
    }
    return base;
  }

  String _labelFor(AppLocalizations t, String type) {
    switch (notificationKey(type)) {
      case 'notifLike':
        return t.notifLike;
      case 'notifComment':
        return t.notifComment;
      case 'notifFollow':
        return t.notifFollow;
      case 'notifTrackApproved':
        return t.notifTrackApproved;
      case 'notifTrackRejected':
        return t.notifTrackRejected;
      case 'notifTrackHidden':
        return t.notifTrackHidden;
      default:
        return t.notifGeneric;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.notifications)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _items.isEmpty && !_loading
            ? ListView(children: [
                const SizedBox(height: 120),
                Center(child: Text(_failed ? t.loadError : t.noNotifications)),
              ])
            : ListView.separated(
                controller: _scroll,
                itemCount: _items.length + 1,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  if (i == _items.length) {
                    return _loading
                        ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                        : const SizedBox(height: 24);
                  }
                  final n = _items[i];
                  return ListTile(
                    leading: Icon(n.isRead ? Icons.notifications_none : Icons.notifications_active,
                        color: n.isRead ? null : Theme.of(context).colorScheme.primary),
                    title: Text(_text(t, n)),
                    subtitle: Text(n.createdAt.toLocal().toString().split('.').first),
                    onTap: () => _open(n),
                  );
                },
              ),
      ),
    );
  }
}
