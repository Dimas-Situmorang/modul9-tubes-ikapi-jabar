import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/preference_helper.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(bool darkMode, this._preferences)
    : super(darkMode ? ThemeMode.dark : ThemeMode.light);
  final PreferenceHelper _preferences;

  Future<void> toggle() async {
    final next = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(next);
    await _preferences.saveDarkMode(next == ThemeMode.dark);
  }
}
