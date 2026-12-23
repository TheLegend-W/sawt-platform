import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _repo.openReports();
      if (mounted) setState(() => _items = rows);
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _set(String id, String status) async {
    try {
      await _repo.setReportStatus(id, status);
      _load();
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return Center(child: Text(tr('noItems')));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, i) {
        final r = _items[i];
        final track = r['audio_tracks'] as Map<String, dynamic>? ?? {};
        return ListTile(
          title: Text('${track['title'] ?? r['track_id']} · ${r['reason']}'),
          subtitle: Text(r['details'] as String? ?? ''),
          trailing: Wrap(spacing: 8, children: [
            OutlinedButton(onPressed: () => _set(r['id'] as String, 'reviewing'), child: Text(tr('markReviewing'))),
            OutlinedButton(onPressed: () => _set(r['id'] as String, 'resolved'), child: Text(tr('markResolved'))),
            OutlinedButton(onPressed: () => _set(r['id'] as String, 'dismissed'), child: Text(tr('markDismissed'))),
          ]),
        );
      },
    );
  }
}
