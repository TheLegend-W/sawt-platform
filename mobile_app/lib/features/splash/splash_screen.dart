import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/theme/sawt_colors.dart';
import '../../core/config/env.dart';
import '../../l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) context.go(AppRoutes.onboarding);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.appName,
              style: const TextStyle(
                color: SawtColors.gold,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(t.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SawtColors.white)),
            if (!Env.isConfigured) ...[
              const SizedBox(height: 16),
              Text(t.configMissing,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SawtColors.goldDark)),
            ],
          ],
        ),
      ),
    );
  }
}
