import 'package:flutter/material.dart';

import 'i18n.dart';
import 'pages/auth_gate.dart';

class SawtAdminApp extends StatelessWidget {
  const SawtAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabic,
      builder: (context, arabic, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SAWT Admin',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(primary: Color(0xFFFFD700), surface: Color(0xFF1C1C1C)),
          scaffoldBackgroundColor: const Color(0xFF000000),
        ),
        builder: (context, child) => Directionality(
          textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const AuthGate(),
      ),
    );
  }
}
