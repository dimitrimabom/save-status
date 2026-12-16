import 'dart:ui' show PlatformDispatcher;

import 'fr.dart';

/// What the user chose in Settings › Language.
enum AppLanguage {
  /// Follow the phone: French if the phone is in French, English otherwise.
  system,
  en,
  fr;

  static AppLanguage parse(String? v) => AppLanguage.values.firstWhere(
        (l) => l.name == v,
        orElse: () => AppLanguage.system,
      );
}

/// Current UI language code ('en' or 'fr'). Set once per build of the app root.
abstract final class L10n {
  static String code = 'en';

  static const supported = ['en', 'fr'];

  /// Maps a language choice (and the phone's language) to a supported code.
  static String resolve(AppLanguage pref, [String? deviceCode]) {
    switch (pref) {
      case AppLanguage.en:
        return 'en';
      case AppLanguage.fr:
        return 'fr';
      case AppLanguage.system:
        final d = deviceCode ?? PlatformDispatcher.instance.locale.languageCode;
        return supported.contains(d) ? d : 'en';
    }
  }
}

/// Translates a UI string. The English text is the key; `{name}` placeholders are filled from
/// [args]. A missing French entry falls back to English, so nothing ever shows up blank.
String tr(String en, [Map<String, Object?>? args]) {
  var s = L10n.code == 'fr' ? (frStrings[en] ?? en) : en;
  if (args != null) {
    args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  }
  return s;
}

/// "1 selected" / "{n} selected".
String selectedLabel(int n) => n == 1 ? tr('1 selected') : tr('{n} selected', {'n': n});
