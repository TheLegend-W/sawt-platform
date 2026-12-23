import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Arabic is the default. Switching the locale flips the whole layout to
/// RTL or LTR automatically through Flutter's Directionality.
class LocaleController extends StateNotifier<Locale> {
  LocaleController() : super(const Locale('ar'));

  void toggle() {
    state = state.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
  }
}

final localeProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) => LocaleController());
