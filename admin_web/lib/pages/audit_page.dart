import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class AuditPage extends StatefulWidget {
  const AuditPage({super.key});

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  late final Future<List<Map<String, dynamic>>> _future =
      AdminRepository(Supabase.instance.client).auditLog();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text(tr('failed')));
        final rows = snap.data ?? [];
        if (rows.isEmpty) return Center(child: Text(tr('noItems')));
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, i) {
            final r = rows[i];
            return ListTile(
              title: Text('${r['action']} · ${r['target_type']} · ${r['target_id']}'),
              subtitle: Text('${r['created_at']}'),
            );
          },
        );
      },
    );
  }
}
