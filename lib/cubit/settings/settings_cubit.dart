import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/preferences_service.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.locale, required this.isDark});

  final Locale locale;
  final bool isDark;

  SettingsState copyWith({Locale? locale, bool? isDark}) =>
      SettingsState(locale: locale ?? this.locale, isDark: isDark ?? this.isDark);

  @override
  List<Object?> get props => [locale, isDark];
}

/// Язык и тема; значения сохраняются в SharedPreferences и восстанавливаются при запуске.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs)
      : super(SettingsState(locale: Locale(_prefs.languageCode), isDark: _prefs.isDark));

  final PreferencesService _prefs;

  Future<void> setLanguage(String code) async {
    emit(state.copyWith(locale: Locale(code)));
    await _prefs.setLanguageCode(code);
  }

  Future<void> setDark(bool value) async {
    emit(state.copyWith(isDark: value));
    await _prefs.setDark(value);
  }
}
