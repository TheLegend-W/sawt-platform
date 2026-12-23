import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  final AudioPlayer _player = AudioPlayer();
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  String? _playingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final items = await _repo.reviewQueue();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _error = tr('failed'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _preview(String trackId) async {
    try {
      final url = await _repo.previewUrl(trackId);
      await _player.setUrl(url);
      await _player.play();
      setState(() => _playingId = trackId);
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _approve(String trackId) async {
    try {
      await _repo.reviewTrack(trackId, 'approve');
      _snack(tr('done'));
      _load();
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  Future<void> _reject(String trackId) async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(controller: ctrl, decoration: InputDecoration(labelText: tr('rejectReason')), maxLength: 500),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(tr('confirm'))),
        ],
      ),
    );
    ctrl.dispose();
    if (reason == null || reason.isEmpty) return;
    try {
      await _repo.reviewTrack(trackId, 'reject', reason: reason);
      _snack(tr('done'));
      _load();
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(_error!),
        OutlinedButton(onPressed: _load, child: Text(tr('retry'))),
      ]));
    }
    if (_items.isEmpty) return Center(child: Text(tr('noItems')));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, i) {
        final track = _items[i]['audio_tracks'] as Map<String, dynamic>? ?? {};
        final singer = track['singer_profiles'] as Map<String, dynamic>? ?? {};
        final id = track['id'] as String? ?? _items[i]['track_id'] as String;
        return ListTile(
          title: Text(track['title'] as String? ?? id),
          subtitle: Text(singer['artist_name'] as String? ?? ''),
          trailing: Wrap(spacing: 8, children: [
            IconButton(
              tooltip: tr('preview'),
              icon: Icon(_playingId == id ? Icons.volume_up : Icons.play_circle_outline),
              onPressed: () => _preview(id),
            ),
            OutlinedButton(onPressed: () => _approve(id), child: Text(tr('approve'))),
            OutlinedButton(onPressed: () => _reject(id), child: Text(tr('reject'))),
          ]),
        );
      },
    );
  }
}
