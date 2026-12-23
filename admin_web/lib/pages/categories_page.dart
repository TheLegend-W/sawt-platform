import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/admin_repository.dart';
import '../i18n.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late final AdminRepository _repo = AdminRepository(Supabase.instance.client);
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _repo.categories();
      if (mounted) setState(() => _items = rows);
    } catch (_) {
      _snack(tr('failed'));
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _add() async {
    final slug = TextEditingController();
    final ar = TextEditingController();
    final en = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: slug, decoration: InputDecoration(labelText: tr('slug'))),
          TextField(controller: ar, decoration: InputDecoration(labelText: tr('nameAr'))),
          TextField(controller: en, decoration: InputDecoration(labelText: tr('nameEn'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('save'))),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _repo.addCategory(
          slug: slug.text.trim().toLowerCase(),
          nameAr: ar.text.trim(),
          nameEn: en.text.trim(),
          sortOrder: _items.length + 1,
        );
        _load();
      } catch (_) {
        _snack(tr('failed'));
      }
    }
    slug.dispose();
    ar.dispose();
    en.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(tr('addCategory')),
      ),
      body: _items.isEmpty
          ? Center(child: Text(tr('noItems')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final c = _items[i];
                return SwitchListTile(
                  title: Text('${c['name_ar']} · ${c['name_en']}'),
                  subtitle: Text(c['slug'] as String),
                  value: c['is_active'] as bool? ?? true,
                  onChanged: (v) async {
                    await _repo.setCategoryActive(c['id'] as String, v);
                    _load();
                  },
                );
              },
            ),
    );
  }
}
