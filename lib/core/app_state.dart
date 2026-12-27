import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lang.dart';
import 'speaker.dart';

class AppState extends ChangeNotifier {
  AppState({required this.speaker, required SharedPreferences prefs})
    : _prefs = prefs,
      _slow = prefs.getBool(_slowKey) ?? false {
    final saved = prefs.getString(_langKey);
    _lang = AppLang.values.where((l) => l.name == saved).firstOrNull;
    if (_lang != null) unawaited(_checkVoice());
  }

  static const _langKey = 'lang';
  static const _slowKey = 'slow';

  final Speaker speaker;
  final SharedPreferences _prefs;

  AppLang? _lang;
  bool _slow;
  bool _voiceMissing = false;

  /// Null until the user has picked a language for the first time.
  AppLang? get chosenLang => _lang;
  AppLang get lang => _lang ?? AppLang.ur;
  bool get slow => _slow;

  /// True when this device has no voice for the current language.
  bool get voiceMissing => _voiceMissing;

  String text(Phrase phrase) => phrase.of(lang);

  void setLang(AppLang value) {
    if (_lang == value) return;
    _lang = value;
    _voiceMissing = false;
    unawaited(_prefs.setString(_langKey, value.name));
    notifyListeners();
    unawaited(_checkVoice());
  }

  void toggleSlow() {
    _slow = !_slow;
    unawaited(_prefs.setBool(_slowKey, _slow));
    notifyListeners();
  }

  Future<void> say(Phrase phrase) => speaker.speak(phrase.of(lang), lang, slow: _slow);

  Future<void> hush() => speaker.stop();

  Future<void> _checkVoice() async {
    final checked = lang;
    final ok = await speaker.supports(checked);
    if (checked != lang || _voiceMissing == !ok) return;
    _voiceMissing = !ok;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Rebuilds the caller when the language or speed changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For callbacks and initState: no rebuild subscription.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
