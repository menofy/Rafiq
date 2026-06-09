import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../constants/app_constants.dart';
import 'app_shared_preferences.dart';

class LocaleService {
  LocaleService();

  static const Locale _defaultLocale = Locale('en');

  Locale getCurrentLocale() {
    final stored = AppPreferences().getData(AppConstants.localeKey);

    if (stored is String && stored.trim().isNotEmpty) {
      return Locale(stored.trim());
    }

    return _defaultLocale;
  }

  Future<void> setLocale(BuildContext context, String languageCode) async {
    final normalizedCode = languageCode.trim();

    await AppPreferences().setData(AppConstants.localeKey, normalizedCode);

    if (!context.mounted) return;

    await context.setLocale(Locale(normalizedCode));
  }
}
