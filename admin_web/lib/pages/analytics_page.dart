import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  Map<String, dynamic>? _stats;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _failed = false; });
    try {
      final s = await _repo.stats(days: 7);
      if (mounted) setState(() => _stats = s);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed || _stats == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(tr('failed')),
        OutlinedButton(onPressed: _load, child: Text(tr('retry'))),
      ]));
    }
    final s = _stats!;
    final top = (s['top_tracks'] as List?) ?? const [];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(tr('lastDays'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 16, runSpacing: 16, children: [
          _Stat(tr('newUsers'), s['new_users']),
          _Stat(tr('submissions'), s['submissions']),
          _Stat(tr('approvals'), s['approvals']),
          _Stat(tr('rejections'), s['rejections']),
          _Stat(tr('plays'), s['plays']),
        ]),
        const SizedBox(height: 28),
        Text(tr('topTracks'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (top.isEmpty) Text(tr('noItems')),
        for (final raw in top)
          ListTile(
            dense: true,
            title: Text((raw as Map)['title'] as String? ?? ''),
            trailing: Text('${raw['plays_count']} · ${raw['likes_count']}'),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB8860B)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label),
        const SizedBox(height: 6),
        Text('${value ?? 0}', style: const TextStyle(fontSize: 26, color: Color(0xFFFFD700))),
      ]),
    );
  }
}
