import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(_load(_prefs));

  static const _key = 'locale';
  final SharedPreferences _prefs;

  static Locale _load(SharedPreferences prefs) {
    return Locale(prefs.getString(_key) ?? 'en');
  }

  Future<void> setLocale(Locale locale) async {
    emit(locale);
    await _prefs.setString(_key, locale.languageCode);
  }
}
