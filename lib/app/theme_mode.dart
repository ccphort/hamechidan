import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// App-wide light/dark preference for the library screens, persisted in Hive.
final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

ThemeMode loadThemeMode() {
  final saved = Hive.isBoxOpen('settings')
      ? Hive.box<dynamic>('settings').get('themeMode', defaultValue: 'system') as String
      : 'system';
  return switch (saved) { 'light' => ThemeMode.light, 'dark' => ThemeMode.dark, _ => ThemeMode.system };
}

void setThemeMode(ThemeMode value) {
  themeModeNotifier.value = value;
  if (Hive.isBoxOpen('settings')) {
    Hive.box<dynamic>('settings').put(
      'themeMode',
      switch (value) { ThemeMode.light => 'light', ThemeMode.dark => 'dark', _ => 'system' },
    );
  }
}
