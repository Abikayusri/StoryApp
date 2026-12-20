import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const localeKey = 'locale';

  final SharedPreferences preferences;

  LocaleProvider({required this.preferences});

  // Null until the user picks a language, so the app follows the device.
  Locale? get locale {
    final languageCode = preferences.getString(localeKey);
    return languageCode == null ? null : Locale(languageCode);
  }

  Future<void> setLocale(Locale locale) async {
    await preferences.setString(localeKey, locale.languageCode);
    notifyListeners();
  }
}
