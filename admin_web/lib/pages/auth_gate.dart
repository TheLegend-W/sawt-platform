import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../data/admin_repository.dart';
import '../i18n.dart';
import 'admin_shell.dart';
import 'login_page.dart';

/// Shows the login page, the admin shell, or an access-denied message.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _isAdmin;
  bool _checking = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    if (Env.isConfigured) {
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((_) => _check());
      _check();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (!Env.isConfigured) return;
    if (Supabase.instance.client.auth.currentSession == null) {
      if (mounted) setState(() => _isAdmin = null);
      return;
    }
    setState(() => _checking = true);
    final ok = await AdminRepository(Supabase.instance.client).isAdmin();
    if (!mounted) return;
    setState(() {
      _isAdmin = ok;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Env.isConfigured) {
      return const Scaffold(body: Center(child: Text('SUPABASE_URL / SUPABASE_ANON_KEY missing')));
    }
    if (_checking) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (Supabase.instance.client.auth.currentSession == null) return const LoginPage();
    if (_isAdmin == true) return const AdminShell();
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('notAdmin')),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Supabase.instance.client.auth.signOut(),
            child: Text(tr('logout')),
          ),
        ]),
      ),
    );
  }
}
