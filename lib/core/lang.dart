import 'package:flutter/widgets.dart';

enum AppLang {
  ur(Locale('ur'), 'ur-PK', 'اردو'),
  en(Locale('en'), 'en-US', 'English');

  const AppLang(this.locale, this.speechTag, this.label);

  final Locale locale;
  final String speechTag;
  final String label;

  AppLang get other => this == ur ? en : ur;
}

/// One phrase in both languages. Every visible phrase in the app is a [Phrase],
/// so anything that can be read can also be spoken.
class Phrase {
  const Phrase(this.en, this.ur);

  final String en;
  final String ur;

  String of(AppLang lang) => lang == AppLang.ur ? ur : en;
}
