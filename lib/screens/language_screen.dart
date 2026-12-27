import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/lang.dart';
import '../core/theme.dart';
import '../data/content.dart';

/// First launch: one question, two answers, each written in its own script.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.ink,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Center(
                      child: Icon(Icons.record_voice_over, size: 112, color: Palette.sun),
                    ),
                  ),
                  Expanded(flex: 3, child: _choice(context, AppLang.ur, Palette.farming)),
                  const SizedBox(height: 16),
                  Expanded(flex: 3, child: _choice(context, AppLang.en, Palette.phone)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice(BuildContext context, AppLang lang, Color color) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        key: ValueKey('choose-${lang.name}'),
        borderRadius: BorderRadius.circular(28),
        onTap: () {
          final app = AppScope.read(context);
          app.setLang(lang);
          app.say(Say.welcome);
        },
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.volume_up, color: Colors.white, size: 52),
                  const SizedBox(width: 24),
                  Text(
                    lang.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
