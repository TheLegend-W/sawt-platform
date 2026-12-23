import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/sawt_colors.dart';
import '../../l10n/app_localizations.dart';
import '../discovery/domain/models.dart';
import '../discovery/presentation/providers.dart';
import '../discovery/presentation/track_tile.dart';

class SingerProfileScreen extends ConsumerStatefulWidget {
  const SingerProfileScreen({super.key, required this.singerId});

  final String singerId;

  @override
  ConsumerState<SingerProfileScreen> createState() => _SingerProfileScreenState();
}

class _SingerProfileScreenState extends ConsumerState<SingerProfileScreen> {
  SingerProfile? _singer;
  List<Track> _tracks = const [];
  bool _following = false;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(discoveryRepositoryProvider);
    try {
      final singer = await repo.fetchSinger(widget.singerId);
      final tracks = await repo.fetchSingerTracks(widget.singerId);
      final following = await repo.isFollowing(widget.singerId);
      if (!mounted) return;
      setState(() {
        _singer = singer;
        _tracks = tracks;
        _following = following;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() { _failed = true; _loading = false; });
    }
  }

  Future<void> _toggleFollow() async {
    final t = AppLocalizations.of(context)!;
    final repo = ref.read(discoveryRepositoryProvider);
    try {
      await repo.setFollowing(widget.singerId, !_following);
      if (!mounted) return;
      setState(() => _following = !_following);
      await _refreshCounts();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.actionFailed)));
    }
  }

  Future<void> _refreshCounts() async {
    try {
      final singer = await ref.read(discoveryRepositoryProvider).fetchSinger(widget.singerId);
      if (mounted) setState(() => _singer = singer);
    } catch (_) {}
  }

  Future<void> _block() async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref.read(discoveryRepositoryProvider).blockUser(widget.singerId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.blocked)));
      Navigator.of(context).maybePop();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.actionFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final singer = _singer;
    return Scaffold(
      appBar: AppBar(
        title: Text(singer?.artistName ?? t.singerProfile),
        actions: [
          if (singer != null)
            PopupMenuButton<String>(
              onSelected: (v) { if (v == 'block') _block(); },
              itemBuilder: (_) => [PopupMenuItem(value: 'block', child: Text(t.block))],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_failed || singer == null)
              ? Center(child: Text(t.singerNotFound))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(singer.artistName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: SawtColors.gold)),
                    if (singer.username != null) Text('@${singer.username}'),
                    if (singer.verified) Text(t.verified, style: const TextStyle(color: SawtColors.goldDark)),
                    const SizedBox(height: 12),
                    if (singer.bio != null) Text(singer.bio!),
                    const SizedBox(height: 12),
                    Wrap(spacing: 16, children: [
                      Text('${t.followers}: ${singer.followersCount}'),
                      Text('${t.published}: ${singer.publishedCount}'),
                      Text('${t.totalPlays}: ${singer.totalPlays}'),
                    ]),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _toggleFollow,
                      child: Text(_following ? t.unfollow : t.follow),
                    ),
                    const Divider(height: 32),
                    ..._tracks.map((tr) => TrackTile(track: tr)),
                  ],
                ),
    );
  }
}
