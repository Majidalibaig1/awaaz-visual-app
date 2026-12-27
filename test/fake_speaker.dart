import 'package:awaaz/core/lang.dart';
import 'package:awaaz/core/speaker.dart';
import 'package:flutter/foundation.dart';

class FakeSpeaker implements Speaker {
  FakeSpeaker({this.voices = const {AppLang.ur, AppLang.en}});

  final Set<AppLang> voices;
  final List<({String text, AppLang lang, bool slow})> spoken = [];
  int stops = 0;

  @override
  final ValueNotifier<bool> speaking = ValueNotifier(false);

  @override
  Future<bool> supports(AppLang lang) async => voices.contains(lang);

  @override
  Future<void> speak(String text, AppLang lang, {required bool slow}) async =>
      spoken.add((text: text, lang: lang, slow: slow));

  @override
  Future<void> stop() async => stops++;
}
