import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  late Future<Map<String, int>> _future;

  @override
  void initState() {
    super.initState();
    _future = AdminRepository(Supabase.instance.client).overview();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: FutureBuilder<Map<String, int>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text(tr('failed')));
          final d = snap.data!;
          return Wrap(spacing: 16, runSpacing: 16, children: [
            _Card(tr('pending'), d['pending']!),
            _Card(tr('approved'), d['approved']!),
            _Card(tr('users_count'), d['users']!),
            _Card(tr('openReports'), d['openReports']!),
          ]);
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB8860B)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label),
        const SizedBox(height: 8),
        Text('$value', style: const TextStyle(fontSize: 32, color: Color(0xFFFFD700))),
      ]),
    );
  }
}
