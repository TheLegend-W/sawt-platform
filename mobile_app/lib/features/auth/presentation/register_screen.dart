import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router.dart';
import '../../../core/config/env.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _country = TextEditingController();
  String _userType = 'listener';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_fullName, _username, _email, _password, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final signedIn = await AuthRepository(Supabase.instance.client).register(
        email: _email.text.trim(),
        password: _password.text,
        username: _username.text.trim().toLowerCase(),
        fullName: _fullName.text.trim(),
        country: _country.text.trim(),
        userType: _userType,
      );
      if (!mounted) return;
      if (signedIn) {
        context.go(AppRoutes.home);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.checkEmail)));
        context.go(AppRoutes.login);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.registerFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v, AppLocalizations t) => (v == null || v.trim().isEmpty) ? t.fieldRequired : null;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.register)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _fullName,
              decoration: InputDecoration(labelText: t.fullName),
              validator: (v) => _required(v, t),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _username,
              decoration: InputDecoration(labelText: t.username),
              validator: (v) => (v == null || !isValidUsername(v)) ? t.usernameInvalid : null,
            ),
            const SizedBox(height: 16),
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
              validator: (v) => (v == null || !isValidPassword(v)) ? t.passwordTooShort : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _country,
              decoration: InputDecoration(labelText: t.country),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _userType,
              decoration: InputDecoration(labelText: t.userTypeLabel),
              items: [
                DropdownMenuItem(value: 'listener', child: Text(t.userTypeListener)),
                DropdownMenuItem(value: 'singer', child: Text(t.userTypeSinger)),
                DropdownMenuItem(value: 'producer', child: Text(t.userTypeProducer)),
              ],
              onChanged: (v) => setState(() => _userType = v ?? 'listener'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_busy || !Env.isConfigured) ? null : _submit,
              child: _busy
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(t.register),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.login),
              child: Text(t.haveAccount),
            ),
          ],
        ),
      ),
    );
  }
}
