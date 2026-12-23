import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../player/track_player.dart';
import '../domain/models.dart';
import 'providers.dart';

class TrackDetailScreen extends ConsumerStatefulWidget {
  const TrackDetailScreen({super.key, required this.trackId});

  final String trackId;

  @override
  ConsumerState<TrackDetailScreen> createState() => _TrackDetailScreenState();
}

class _TrackDetailScreenState extends ConsumerState<TrackDetailScreen> {
  Track? _track;
  List<CommentItem> _comments = const [];
  bool _liked = false;
  bool _saved = false;
  bool _loading = true;
  bool _failed = false;
  late final TrackPlayer _player;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _player = TrackPlayer(ref.read(discoveryRepositoryProvider).playbackUrl);
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(discoveryRepositoryProvider);
    try {
      final track = await repo.fetchTrack(widget.trackId);
      final liked = await repo.isLiked(widget.trackId);
      final saved = await repo.isSaved(widget.trackId);
      final comments = await repo.fetchComments(widget.trackId);
      if (!mounted) return;
      setState(() {
        _track = track;
        _liked = liked;
        _saved = saved;
        _comments = comments;
        _loading = false;
      });
      // Playback failures are shown by the player area, not as a page error.
      _player.load(widget.trackId).catchError((_) {});
    } catch (_) {
      if (mounted) setState(() { _failed = true; _loading = false; });
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _toggleLike() async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref.read(discoveryRepositoryProvider).setLiked(widget.trackId, !_liked);
      final track = await ref.read(discoveryRepositoryProvider).fetchTrack(widget.trackId);
      if (mounted) setState(() { _liked = !_liked; _track = track; });
    } catch (_) {
      _snack(t.actionFailed);
    }
  }

  Future<void> _toggleSave() async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref.read(discoveryRepositoryProvider).setSaved(widget.trackId, !_saved);
      if (mounted) setState(() => _saved = !_saved);
    } catch (_) {
      _snack(t.actionFailed);
    }
  }

  Future<void> _postComment() async {
    final t = AppLocalizations.of(context)!;
    final body = _commentCtrl.text.trim();
    if (body.isEmpty || body.length > 1000) return;
    try {
      await ref.read(discoveryRepositoryProvider).addComment(widget.trackId, body);
      _commentCtrl.clear();
      final comments = await ref.read(discoveryRepositoryProvider).fetchComments(widget.trackId);
      if (mounted) setState(() => _comments = comments);
    } catch (_) {
      _snack(t.actionFailed);
    }
  }

  Future<void> _report() async {
    final t = AppLocalizations.of(context)!;
    final reasons = {
      'inappropriate': t.reasonInappropriate,
      'spam': t.reasonSpam,
      'copyright': t.reasonCopyright,
      'other': t.reasonOther,
    };
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(t.reportReasonTitle)),
          for (final e in reasons.entries)
            ListTile(title: Text(e.value), onTap: () => Navigator.pop(ctx, e.key)),
        ]),
      ),
    );
    if (picked == null) return;
    try {
      await ref.read(discoveryRepositoryProvider).reportTrack(widget.trackId, picked);
      _snack(t.reportSent);
    } catch (_) {
      _snack(t.actionFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final track = _track;
    return Scaffold(
      appBar: AppBar(
        title: Text(track?.title ?? t.play),
        actions: [
          IconButton(icon: const Icon(Icons.flag_outlined), tooltip: t.reportTrack, onPressed: _report),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_failed || track == null)
              ? Center(child: Text(t.trackNotFound))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    InkWell(
                      onTap: () => context.push(AppRoutes.singerPath(track.singerId)),
                      child: Text(track.artistName, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    if (track.description != null) ...[
                      const SizedBox(height: 8),
                      Text(track.description!),
                    ],
                    const SizedBox(height: 16),
                    _PlayerControls(player: _player.player),
                    const SizedBox(height: 8),
                    Row(children: [
                      IconButton(
                        icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
                        tooltip: _liked ? t.unlike : t.like,
                        onPressed: _toggleLike,
                      ),
                      Text('${track.likesCount}'),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
                        tooltip: _saved ? t.unsave : t.save,
                        onPressed: _toggleSave,
                      ),
                      const SizedBox(width: 16),
                      Text('${track.playsCount} ${t.plays}'),
                    ]),
                    const Divider(height: 32),
                    Text(t.comments, style: Theme.of(context).textTheme.titleMedium),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          maxLength: 1000,
                          decoration: InputDecoration(hintText: t.addComment),
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.send), tooltip: t.send, onPressed: _postComment),
                    ]),
                    for (final c in _comments)
                      ListTile(
                        title: Text(c.authorName),
                        subtitle: Text(c.body),
                      ),
                  ],
                ),
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls({required this.player});

  final AudioPlayer player;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return StreamBuilder<PlayerState>(
      stream: player.playerStateStream,
      builder: (context, snap) {
        final playing = snap.data?.playing ?? false;
        return Row(children: [
          IconButton.filled(
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            tooltip: playing ? t.pause : t.play,
            onPressed: () => playing ? player.pause() : player.play(),
          ),
          Expanded(
            child: StreamBuilder<Duration>(
              stream: player.positionStream,
              builder: (context, pos) {
                final total = player.duration ?? Duration.zero;
                final current = pos.data ?? Duration.zero;
                final max = total.inMilliseconds.toDouble();
                return Slider(
                  value: max <= 0 ? 0 : current.inMilliseconds.clamp(0, total.inMilliseconds).toDouble(),
                  max: max <= 0 ? 1 : max,
                  onChanged: max <= 0 ? null : (v) => player.seek(Duration(milliseconds: v.toInt())),
                );
              },
            ),
          ),
        ]);
      },
    );
  }
}
