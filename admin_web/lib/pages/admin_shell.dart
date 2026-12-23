import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import 'analytics_page.dart';
import 'audit_page.dart';
import 'categories_page.dart';
import 'overview_page.dart';
import 'reports_page.dart';
import 'review_page.dart';
import 'settings_page.dart';
import 'users_page.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _sections = <_Section>[
    _Section('overview', Icons.dashboard_outlined, OverviewPage()),
    _Section('review', Icons.fact_check_outlined, ReviewPage()),
    _Section('users', Icons.people_outline, UsersPage()),
    _Section('categories', Icons.category_outlined, CategoriesPage()),
    _Section('reports', Icons.flag_outlined, ReportsPage()),
    _Section('settings', Icons.settings_outlined, SettingsPage()),
    _Section('analytics', Icons.insights_outlined, AnalyticsPage()),
    _Section('audit', Icons.history, AuditPage()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(children: [
        NavigationRail(
          extended: MediaQuery.sizeOf(context).width >= 1100,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final s in _sections)
              NavigationRailDestination(icon: Icon(s.icon), label: Text(tr(s.key))),
          ],
          trailing: Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: tr('logout'),
                    icon: const Icon(Icons.logout),
                    onPressed: () => Supabase.instance.client.auth.signOut(),
                  ),
                  IconButton(
                    tooltip: 'Language',
                    icon: const Icon(Icons.language),
                    onPressed: () => isArabic.value = !isArabic.value,
                  ),
                ]),
              ),
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: _sections[_index].page),
      ]),
    );
  }
}

class _Section {
  const _Section(this.key, this.icon, this.page);

  final String key;
  final IconData icon;
  final Widget page;
}
