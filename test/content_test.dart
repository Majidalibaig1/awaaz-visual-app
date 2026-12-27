import 'package:awaaz/core/lang.dart';
import 'package:awaaz/core/theme.dart';
import 'package:awaaz/data/content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  final phrases = <Phrase>[
    emergencyTitle,
    learnTitle,
    for (final h in helplines) ...[h.title, h.confirm],
    for (final w in quizWords) w.word,
    for (final t in topics) ...[
      t.title,
      for (final g in t.guides) ...[g.title, for (final s in g.steps) s.say],
    ],
  ];

  test('every phrase has English and real Urdu script', () {
    final arabic = RegExp(r'[\u0600-\u06FF]');
    final latin = RegExp('[A-Za-z]');
    for (final p in phrases) {
      expect(latin.hasMatch(p.en) && !arabic.hasMatch(p.en), isTrue, reason: p.en);
      expect(arabic.hasMatch(p.ur) && !latin.hasMatch(p.ur), isTrue, reason: p.en);
    }
  });

  test('white pictures stay readable on every tile colour (WCAG AA)', () {
    for (final c in [
      Palette.emergency,
      Palette.learn,
      Palette.yes,
      for (final t in topics) t.color,
    ]) {
      expect(contrast(c, Colors.white), greaterThanOrEqualTo(4.5));
    }
  });
}
