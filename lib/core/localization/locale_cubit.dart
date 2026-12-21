import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  final SharedPreferences prefs;
  static const String _localeKey = 'app_locale';

  LocaleCubit(this.prefs) : super(_getInitialLocale(prefs));

  static Locale _getInitialLocale(SharedPreferences prefs) {
    final languageCode = prefs.getString(_localeKey);
    if (languageCode == 'en') {
      return const Locale('en');
    }
    return const Locale('ar'); // Arabic by default
  }

  void setLocale(Locale locale) {
    if (state.languageCode == locale.languageCode) return;
    emit(locale);
    unawaited(prefs.setString(_localeKey, locale.languageCode));
  }

  void toggleLocale() {
    final newLocale = state.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    setLocale(newLocale);
  }
}
