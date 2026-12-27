import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/lang.dart';
import '../core/theme.dart';
import '../data/content.dart';
import '../widgets/common.dart';

/// Hear a word, touch its picture. The written word appears once it is found,
/// linking sound, picture and spelling.
class QuizScreen extends StatefulWidget {
  QuizScreen({super.key, Random? random}) : random = random ?? Random();

  final Random random;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _choices = 4;
  static const _starsToWin = 5;

  late List<QuizWord> _options;
  late QuizWord _answer;
  final Set<QuizWord> _wrong = {};
  bool _solved = false;
  int _stars = 0;
  Timer? _nextRound;

  @override
  void initState() {
    super.initState();
    _deal();
  }

  @override
  void dispose() {
    _nextRound?.cancel();
    super.dispose();
  }

  void _deal({QuizWord? previous}) {
    _options = ([...quizWords]..shuffle(widget.random)).take(_choices).toList();
    final fresh = _options.where((w) => w != previous).toList();
    _answer = fresh[widget.random.nextInt(fresh.length)];
    _wrong.clear();
    _solved = false;
    AppScope.read(context).say(_answer.word);
  }

  void _pick(QuizWord word) {
    if (_solved || _wrong.contains(word)) return;
    final app = AppScope.read(context);
    if (word != _answer) {
      setState(() => _wrong.add(word));
      app.say(
        Phrase('${Say.tryAgain.en} ${_answer.word.en}', '${Say.tryAgain.ur} ${_answer.word.ur}'),
      );
      return;
    }
    setState(() {
      _solved = true;
      _stars = _stars == _starsToWin ? 1 : _stars + 1;
    });
    app.say(Say.wellDone);
    _nextRound = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _deal(previous: _answer));
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AppFrame(
      help: _answer.word,
      color: Palette.learn,
      icon: Icons.hearing,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _starsToWin; i++)
                      Icon(
                        i < _stars ? Icons.star : Icons.star_border,
                        size: 40,
                        color: i < _stars ? const Color(0xFFE09B00) : Colors.black26,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: Center(
                    child: _solved
                        ? Text(
                            app.text(_answer.word),
                            style: Theme.of(context).textTheme.headlineMedium!
                                .copyWith(fontSize: 40),
                          )
                        : SpeakButton(
                            phrase: _answer.word,
                            size: 92,
                            background: Palette.learn,
                            foreground: Colors.white,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: _row(app, _options.sublist(0, 2))),
                      const SizedBox(height: 14),
                      Expanded(child: _row(app, _options.sublist(2))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(AppState app, List<QuizWord> words) => Row(
    children: [
      Expanded(child: _card(app, words[0])),
      const SizedBox(width: 14),
      Expanded(child: _card(app, words[1])),
    ],
  );

  Widget _card(AppState app, QuizWord word) {
    final right = _solved && word == _answer;
    final wrong = _wrong.contains(word);
    return Semantics(
      button: true,
      label: app.text(word.word),
      excludeSemantics: true,
      child: Material(
        color: right ? Palette.yes : Palette.card,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('quiz-${word.word.en}'),
          onTap: () => _pick(word),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FittedBox(
                    child: Icon(
                      word.icon,
                      color: right
                          ? Colors.white
                          : wrong
                          ? Colors.black26
                          : Palette.learn,
                    ),
                  ),
                ),
              ),
              if (wrong) const Icon(Icons.close, size: 96, color: Palette.no),
            ],
          ),
        ),
      ),
    );
  }
}
