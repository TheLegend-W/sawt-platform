import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  final _search = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    setState(() => _loading = true);
    try {
      final rows = await _repo.searchUsers(_search.text);
      if (mounted) setState(() => _users = rows);
    } catch (_) {
      _snack(tr('failed'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _toggleSuspend(Map<String, dynamic> u) async {
    final suspended = u['is_suspended'] as bool? ?? false;
    String? reason;
    if (!suspended) {
      final ctrl = TextEditingController();
      reason = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: TextField(controller: ctrl, decoration: InputDecoration(labelText: tr('suspendReason'))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('cancel'))),
            TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(tr('confirm'))),
          ],
        ),
      );
      ctrl.dispose();
      if (reason == null) return;
    }
    try {
      await _repo.setSuspended(u['id'] as String, !suspended, reason: reason);
      _run();
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  Future<void> _editLimit(Map<String, dynamic> u) async {
    final ctrl = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: tr('trackLimit')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(tr('save'))),
        ],
      ),
    );
    ctrl.dispose();
    if (value == null) return;
    try {
      await _repo.setTrackLimit(u['id'] as String, value.isEmpty ? null : int.parse(value));
      _snack(tr('done'));
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  Future<void> _toggleVerified(Map<String, dynamic> u, bool value) async {
    try {
      await _repo.setVerified(u['id'] as String, value);
      _run();
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        TextField(
          controller: _search,
          onSubmitted: (_) => _run(),
          decoration: InputDecoration(hintText: tr('search'), prefixIcon: const Icon(Icons.search)),
        ),
        const SizedBox(height: 12),
        if (_loading) const LinearProgressIndicator(),
        Expanded(
          child: _users.isEmpty
              ? Center(child: Text(tr('noItems')))
              : ListView.separated(
                  itemCount: _users.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final u = _users[i];
                    final suspended = u['is_suspended'] as bool? ?? false;
                    final isSinger = u['user_type'] == 'singer';
                    return ListTile(
                      title: Text('@${u['username']} — ${u['full_name'] ?? ''}'),
                      subtitle: Text('${u['user_type']}${suspended ? ' · ${tr('suspend')}' : ''}'),
                      trailing: Wrap(spacing: 8, children: [
                        if (isSinger) IconButton(
                          tooltip: tr('trackLimit'),
                          icon: const Icon(Icons.tune),
                          onPressed: () => _editLimit(u),
                        ),
                        if (isSinger) Tooltip(
                          message: tr('verified'),
                          child: Switch(
                            value: u['verified'] as bool? ?? false,
                            onChanged: (v) => _toggleVerified(u, v),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _toggleSuspend(u),
                          child: Text(suspended ? tr('unsuspend') : tr('suspend')),
                        ),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
