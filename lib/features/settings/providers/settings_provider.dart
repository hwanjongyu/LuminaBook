import 'package:flutter/material.dart';
import 'package:lumina_book/core/providers/preferences_provider.dart';
import 'package:lumina_book/features/reader/models/reader_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_provider.g.dart';

class SettingsState {
  final ThemeMode themeMode;
  final ReaderTheme readerTheme;
  final double readerFontSize;

  SettingsState({
    required this.themeMode,
    required this.readerTheme,
    required this.readerFontSize,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    ReaderTheme? readerTheme,
    double? readerFontSize,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      readerTheme: readerTheme ?? this.readerTheme,
      readerFontSize: readerFontSize ?? this.readerFontSize,
    );
  }
}

@riverpod
class Settings extends _$Settings {
  static const _keyThemeMode = 'theme_mode';
  static const _keyReaderTheme = 'reader_theme';
  static const _keyReaderFontSize = 'reader_font_size';

  @override
  Future<SettingsState> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    
    final themeIndex = prefs.getInt(_keyThemeMode) ?? ThemeMode.system.index;
    final readerThemeIndex = prefs.getInt(_keyReaderTheme) ?? ReaderTheme.light.index;
    final fontSize = prefs.getDouble(_keyReaderFontSize) ?? 18.0;

    return SettingsState(
      themeMode: ThemeMode.values[themeIndex],
      readerTheme: ReaderTheme.values[readerThemeIndex],
      readerFontSize: fontSize,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt(_keyThemeMode, mode.index);
    
    state = AsyncData(state.value!.copyWith(themeMode: mode));
  }

  Future<void> setReaderTheme(ReaderTheme theme) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt(_keyReaderTheme, theme.index);
    
    state = AsyncData(state.value!.copyWith(readerTheme: theme));
  }

  Future<void> setReaderFontSize(double size) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setDouble(_keyReaderFontSize, size);
    
    state = AsyncData(state.value!.copyWith(readerFontSize: size));
  }
}
