import 'package:awaaz/app.dart';
import 'package:awaaz/core/app_state.dart';
import 'package:awaaz/core/lang.dart';
import 'package:awaaz/data/content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_speaker.dart';

Future<FakeSpeaker> start(
  WidgetTester tester, {
  String? lang,
  Set<AppLang> voices = const {AppLang.ur, AppLang.en},
  Size size = const Size(360, 640),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'lang': ?lang});
  final speaker = FakeSpeaker(voices: voices);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    AwaazApp(
      state: AppState(speaker: speaker, prefs: prefs),
    ),
  );
  await tester.pumpAndSettle();
  return speaker;
}

void main() {
  testWidgets('first launch asks for a language, speaks and remembers it', (tester) async {
    final speaker = await start(tester);
    await tester.tap(find.byKey(const ValueKey('choose-ur')));
    await tester.pumpAndSettle();

    expect(find.text('صحت'), findsOneWidget);
    expect(speaker.spoken.single.text, Say.welcome.ur);
    expect(speaker.spoken.single.lang, AppLang.ur);
    expect((await SharedPreferences.getInstance()).getString('lang'), 'ur');
  });

  testWidgets('switching language flips text, direction and speech', (tester) async {
    final speaker = await start(tester, lang: 'ur');
    expect(Directionality.of(tester.element(find.text('صحت'))), TextDirection.rtl);

    await tester.tap(find.byKey(const ValueKey('lang-en')));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.text('Health'))), TextDirection.ltr);
    expect(speaker.spoken.last.text, Say.home.en);
    expect(speaker.spoken.last.lang, AppLang.en);
  });

  for (final lang in AppLang.values) {
    testWidgets('every guide speaks every step on a small phone (${lang.name})', (tester) async {
      final speaker = await start(tester, lang: lang.name);
      for (final topic in topics) {
        await tester.scrollUntilVisible(find.text(topic.title.of(lang)), 80);
        await tester.tap(find.text(topic.title.of(lang)));
        await tester.pumpAndSettle();
        for (final guide in topic.guides) {
          await tester.scrollUntilVisible(find.text(guide.title.of(lang)), 80);
          await tester.tap(find.text(guide.title.of(lang)));
          await tester.pumpAndSettle();
          for (final step in guide.steps) {
            expect(speaker.spoken.last.text, step.say.of(lang));
            expect(find.text(step.say.of(lang)), findsOneWidget);
            await tester.tap(find.byIcon(Icons.arrow_forward));
            await tester.pumpAndSettle();
          }
          expect(speaker.spoken.last.text, Say.wellDone.of(lang));
          await tester.tap(find.byIcon(Icons.home));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('a helpline asks before calling and can be cancelled', (tester) async {
    final speaker = await start(tester, lang: 'en');
    await tester.tap(find.text(emergencyTitle.en));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1122'));
    await tester.pumpAndSettle();
    expect(speaker.spoken.last.text, helplines.first.confirm.en);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(speaker.spoken.last.text, helplines.first.confirm.en);
  });

  testWidgets('quiz rejects a wrong picture and accepts the right one', (tester) async {
    final speaker = await start(tester, lang: 'en');
    await tester.scrollUntilVisible(find.text(learnTitle.en), 80);
    await tester.tap(find.text(learnTitle.en));
    await tester.pumpAndSettle();
    final answer = speaker.spoken.last.text;

    final wrong = quizWords.firstWhere(
      (w) => w.word.en != answer && find.byKey(ValueKey('quiz-${w.word.en}')).evaluate().isNotEmpty,
    );
    await tester.tap(find.byKey(ValueKey('quiz-${wrong.word.en}')));
    await tester.pumpAndSettle();
    expect(speaker.spoken.last.text, 'Try again. $answer');
    // Counts the empty stars: "Star" is also a quiz picture, so a filled star
    // can be on screen without being a reward.
    expect(find.byIcon(Icons.star_border), findsNWidgets(5));

    await tester.tap(find.byKey(ValueKey('quiz-$answer')));
    await tester.pump();
    expect(speaker.spoken.last.text, Say.wellDone.en);
    expect(find.text(answer), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNWidgets(4));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(speaker.spoken.last.text, isNot(answer));
  });

  testWidgets('slow voice is used and saved', (tester) async {
    final speaker = await start(tester, lang: 'en');
    await tester.tap(find.byIcon(Icons.directions_run));
    await tester.pumpAndSettle();
    expect(speaker.spoken.last.slow, isTrue);
    expect((await SharedPreferences.getInstance()).getBool('slow'), isTrue);
  });

  testWidgets('warns when the device has no Urdu voice', (tester) async {
    await start(tester, lang: 'ur', voices: {AppLang.en});
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lang-en')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_off), findsNothing);
  });
}
