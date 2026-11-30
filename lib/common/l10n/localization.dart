import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as sdk;
import 'package:material_ui/material_ui.dart' as material;
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

/// Stored values are stable and independent of translated labels.
enum AppLanguage { system, en, zhHans }

abstract final class AppLocalization {
  static const preferenceKey = 'app_language';
  static const chinese = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hans',
  );
  static const english = Locale('en');
  static const delegates = <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...material.GlobalMaterialLocalizations.delegates,
    // SDK widgets in dependencies use different localization types.
    // ignore: deprecated_member_use
    sdk.GlobalMaterialLocalizations.delegate,
    // ignore: deprecated_member_use
    sdk.GlobalCupertinoLocalizations.delegate,
  ];

  static Locale resolve(List<Locale>? locales, Iterable<Locale> supported) {
    for (final locale in locales ?? PlatformDispatcher.instance.locales) {
      if (locale.languageCode == 'en') return english;
      if (locale.languageCode != 'zh') continue;
      if (locale.scriptCode == 'Hans') return chinese;
      if (locale.scriptCode == 'Hant') continue;
      if (const ['TW', 'HK', 'MO'].contains(locale.countryCode)) continue;
      return chinese;
    }
    return english;
  }

  static Locale? localeFor(AppLanguage language) => switch (language) {
    AppLanguage.system => null,
    AppLanguage.en => english,
    AppLanguage.zhHans => chinese,
  };

  static AppLanguage language = AppLanguage.system;

  /// Also usable before a widget tree or service locator exists.
  static Locale get currentLocale =>
      localeFor(language) ?? resolve(null, const []);
  static AppLocalizations get current => lookupAppLocalizations(currentLocale);

  static Future<SharedPreferences?> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      language =
          AppLanguage.values.asNameMap()[prefs.getString(preferenceKey)] ??
          AppLanguage.system;
      return prefs;
    } catch (_) {
      language = AppLanguage.system;
      return null;
    }
  }
}

class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit(this.preferences) : super(AppLocalization.language);
  final SharedPreferences? preferences;

  Future<void> setLanguage(AppLanguage language) async {
    if (isClosed || language == state) return;
    AppLocalization.language = language;
    emit(language);
    // A storage failure should not prevent using the selected language now.
    try {
      await preferences?.setString(
        AppLocalization.preferenceKey,
        language.name,
      );
    } catch (_) {
      // Keep the in-memory selection; a later selection can retry persistence.
    }
  }
}

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalization.current;
}
