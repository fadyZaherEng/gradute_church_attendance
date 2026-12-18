import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/hive_service.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(_loadSavedLocale());

  static const String _languageKey = 'language_code';

  static Locale _loadSavedLocale() {
    try {
      final savedCode =
          HiveService.settingsBox.get(_languageKey, defaultValue: 'ar') as String;
      if (savedCode == 'en' || savedCode == 'ar') {
        return Locale(savedCode);
      }
    } catch (_) {
      // Fallback to Arabic if settings box is unavailable
    }
    return const Locale('ar');
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'ar' && locale.languageCode != 'en') return;
    emit(locale);
    try {
      await HiveService.settingsBox.put(_languageKey, locale.languageCode);
    } catch (_) {
      // Ignore persistence errors
    }
  }

  Future<void> toggleLocale() {
    final next = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    return setLocale(next);
  }
}
