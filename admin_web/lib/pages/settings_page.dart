import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  final _limit = TextEditingController();
  final _maxBytes = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _limit.dispose();
    _maxBytes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final s = await _repo.settings();
      _limit.text = '${s['free_track_limit'] ?? ''}';
      _maxBytes.text = '${s['max_upload_bytes'] ?? ''}';
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final limit = int.tryParse(_limit.text.trim());
    final bytes = int.tryParse(_maxBytes.text.trim());
    final messenger = ScaffoldMessenger.of(context);
    if (limit == null || limit < 0 || bytes == null || bytes <= 0) {
      messenger.showSnackBar(SnackBar(content: Text(tr('failed'))));
      return;
    }
    try {
      await _repo.setSetting('free_track_limit', limit);
      await _repo.setSetting('max_upload_bytes', bytes);
      messenger.showSnackBar(SnackBar(content: Text(tr('done'))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(tr('failed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          controller: _limit,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: tr('freeLimit')),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _maxBytes,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: tr('maxBytes')),
        ),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _save, child: Text(tr('save'))),
      ],
    );
  }
}
