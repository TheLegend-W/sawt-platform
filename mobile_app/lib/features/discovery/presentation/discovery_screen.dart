import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../core/config/env.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../data/discovery_repository.dart';
import '../domain/models.dart';
import 'providers.dart';
import 'track_tile.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final List<Track> _tracks = [];

  bool _popular = false;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  String _term = '';
  // Incremented on every reset so responses from an older query are discarded.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    if (Env.isConfigured) _reset();
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 300) _loadMore();
  }

  Future<void> _reset() async {
    setState(() {
      _generation++;
      _tracks.clear();
      _hasMore = true;
      _error = null;
      _loading = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final gen = _generation;
    setState(() => _loading = true);
    try {
      final page = await ref.read(discoveryRepositoryProvider).fetchFeed(
            offset: _tracks.length,
            search: _term,
            popular: _popular,
          );
      if (!mounted || gen != _generation) return;
      setState(() {
        _tracks.addAll(page);
        _hasMore = page.length == DiscoveryRepository.pageSize;
      });
    } catch (e) {
      if (mounted && gen == _generation) setState(() => _error = e);
    } finally {
      if (mounted && gen == _generation) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    final t = AppLocalizations.of(context);
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) context.go(AppRoutes.login);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.signOutFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (!Env.isConfigured) {
      return Scaffold(body: Center(child: Padding(
        padding: const EdgeInsets.all(24), child: Text(t.configMissing, textAlign: TextAlign.center))));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t.homeTitle),
        actions: [
          _NotificationBell(onOpen: () => context.push(AppRoutes.notifications)),
          IconButton(icon: const Icon(Icons.logout), tooltip: t.logout, onPressed: _signOut),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: t.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (value) {
                _term = value;
                _reset();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(t.sortRecent)),
                ButtonSegment(value: true, label: Text(t.sortPopular)),
              ],
              selected: {_popular},
              onSelectionChanged: (s) {
                _popular = s.first;
                _reset();
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildList(t)),
        ],
      ),
    );
  }

  Widget _buildList(AppLocalizations t) {
    if (_tracks.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_tracks.isEmpty && _error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t.loadError),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _reset, child: Text(t.retry)),
        ]),
      );
    }
    if (_tracks.isEmpty) {
      return Center(child: Text(t.noTracks));
    }
    return RefreshIndicator(
      onRefresh: _reset,
      child: ListView.separated(
        controller: _scroll,
        itemCount: _tracks.length + 1,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i < _tracks.length) return TrackTile(track: _tracks[i]);
          if (_loading) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (_error != null) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: OutlinedButton(onPressed: _loadMore, child: Text(t.retry))),
            );
          }
          return const SizedBox(height: 24);
        },
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FutureBuilder<int>(
      future: NotificationsRepository(Supabase.instance.client).unreadCount(),
      builder: (context, snap) {
        final n = snap.data ?? 0;
        return IconButton(
          tooltip: t.notifications,
          onPressed: onOpen,
          icon: Badge(
            isLabelVisible: n > 0,
            label: Text(n > 99 ? '99+' : '$n'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
