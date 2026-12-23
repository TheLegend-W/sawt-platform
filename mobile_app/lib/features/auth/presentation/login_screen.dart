import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../core/config/env.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthRepository(Supabase.instance.client)
          .signIn(_email.text.trim(), _password.text);
      if (mounted) context.go(AppRoutes.home);
    } on AuthException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.loginFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.login)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (!Env.isConfigured) Text(t.configMissing),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: t.email),
              validator: (v) => (v == null || !isValidEmail(v)) ? t.invalidEmail : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(labelText: t.password),
              validator: (v) => (v == null || v.isEmpty) ? t.fieldRequired : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_busy || !Env.isConfigured) ? null : _submit,
              child: _busy
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(t.login),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.register),
              child: Text(t.noAccount),
            ),
          ],
        ),
      ),
    );
  }
}
