import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../data/content.dart';
import '../widgets/common.dart';
import '../widgets/spoon_picture.dart';

/// Walks through a guide one picture at a time, speaking each step on arrival.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, required this.guide, required this.color});

  final Guide guide;
  final Color color;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  int _index = 0;

  List<GuideStep> get _steps => widget.guide.steps;
  bool get _done => _index == _steps.length;

  @override
  void initState() {
    super.initState();
    AppScope.read(context).say(_steps.first.say);
  }

  void _go(int index) {
    setState(() => _index = index);
    AppScope.read(context).say(_done ? Say.wellDone : _steps[index].say);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final phrase = _done ? Say.wellDone : _steps[_index].say;
    return AppFrame(
      help: phrase,
      color: widget.color,
      icon: widget.guide.icon,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Progress(count: _steps.length, index: _index, color: widget.color),
                const SizedBox(height: 14),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: app.text(phrase),
                    excludeSemantics: true,
                    child: Material(
                      color: Palette.card,
                      borderRadius: BorderRadius.circular(28),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => app.say(phrase),
                        child: SizedBox.expand(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: _done
                                ? const FittedBox(child: Icon(Icons.verified, color: Palette.yes))
                                : _StepPicture(step: _steps[_index], color: widget.color),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 84),
                  child: Center(
                    child: Text(
                      app.text(phrase),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _NavButton(
                        icon: Icons.arrow_back,
                        label: app.text(Say.back),
                        color: Palette.ink,
                        outlined: true,
                        onTap: _index == 0 ? null : () => _go(_index - 1),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: _NavButton(
                        icon: _done ? Icons.home : Icons.arrow_forward,
                        label: app.text(Say.next),
                        color: Palette.yes,
                        onTap: _done ? () => Navigator.of(context).pop() : () => _go(_index + 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepPicture extends StatelessWidget {
  const _StepPicture({required this.step, required this.color});

  final GuideStep step;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final columns = step.count > 3 ? 3 : step.count;
    final picture = FittedBox(
      child: SizedBox(
        width: columns * 100,
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < step.count; i++)
              step.spoonFill == null
                  ? Icon(step.icon, size: 100, color: color)
                  : SpoonPicture(fill: step.spoonFill!, color: color),
          ],
        ),
      ),
    );
    final mark = step.mark;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(child: picture),
        if (mark != null)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Icon(
              mark ? Icons.check_circle : Icons.cancel,
              size: 76,
              color: mark ? Palette.yes : Palette.no,
            ),
          ),
        if (step.badge != null)
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(
                color: Palette.sun,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                step.badge!,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.count, required this.index, required this.color});

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i <= index ? color : Colors.black12,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: IconButton(
        tooltip: label,
        iconSize: 44,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: outlined ? Palette.card : color,
          foregroundColor: outlined ? color : Colors.white,
          disabledBackgroundColor: Colors.black.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        icon: Icon(icon),
      ),
    );
  }
}
