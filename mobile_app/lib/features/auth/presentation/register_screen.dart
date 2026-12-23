import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';

/// Phase 1 placeholder. Fields follow spec section 4. Profile image and user
/// type are added when the backend profile tables exist (phase 2).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.register)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(decoration: InputDecoration(labelText: t.fullName)),
          const SizedBox(height: 16),
          TextField(decoration: InputDecoration(labelText: t.username)),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: t.email),
          ),
          const SizedBox(height: 16),
          TextField(
            obscureText: true,
            decoration: InputDecoration(labelText: t.password),
          ),
          const SizedBox(height: 16),
          TextField(decoration: InputDecoration(labelText: t.country)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () {}, child: Text(t.register)),
          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: Text(t.haveAccount),
          ),
        ],
      ),
    );
  }
}
