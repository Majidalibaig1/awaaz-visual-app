import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/lang.dart';
import '../core/theme.dart';
import '../data/content.dart';

/// Shared frame: back, language switch and a "say it again" button are in the
/// same place on every screen, so they only have to be learned once.
class AppFrame extends StatelessWidget {
  const AppFrame({
    super.key,
    required this.help,
    required this.child,
    this.color = Palette.ink,

    this.icon,
    this.showSpeed = false,
  });

  /// Spoken when the speaker is pressed or the language is switched.
  final Phrase help;
  final Widget child;
  final Color color;

  final IconData? icon;
  final bool showSpeed;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        backgroundColor: color,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 12,
        title: Row(
          children: [
            if (canPop)
              IconButton(
                iconSize: 36,
                tooltip: app.text(Say.back),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
              ),
            if (icon != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: Icon(icon, size: 36),
              ),
            if (showSpeed) const _SpeedButton(),
          ],
        ),
        actions: [
          LanguageSwitch(help: help),
          const SizedBox(width: 8),
          SpeakButton(phrase: help, size: 52, background: Palette.sun, foreground: Palette.ink),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (app.voiceMissing) const _NoVoiceBar(),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _SpeedButton extends StatelessWidget {
  const _SpeedButton();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return IconButton(
      iconSize: 36,
      tooltip: app.text(app.slow ? Say.slowOn : Say.slowOff),
      onPressed: () {
        app.toggleSlow();
        app.say(app.slow ? Say.slowOn : Say.slowOff);
      },
      icon: Icon(app.slow ? Icons.directions_walk : Icons.directions_run),
    );
  }
}

class _NoVoiceBar extends StatelessWidget {
  const _NoVoiceBar();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Container(
      width: double.infinity,
      color: Palette.sun,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.volume_off, size: 32, color: Palette.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              app.text(Say.noVoice),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// Both languages stay visible, each in its own script, so a user who lands in
/// the wrong one can always recognise the way back.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, required this.help});

  final Phrase help;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    Widget half(AppLang lang, String label) {
      final on = app.lang == lang;
      return Semantics(
        button: true,
        selected: on,
        label: lang.label,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey('lang-${lang.name}'),
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            app.setLang(lang);
            app.say(help);
          },
          child: Container(
            constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: on ? Palette.ink : Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: Material(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [half(AppLang.ur, 'اردو'), half(AppLang.en, 'EN')],
          ),
        ),
      ),
    );
  }
}

class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.phrase,
    this.size = 56,
    this.background = Colors.white,
    this.foreground = Palette.ink,
  });

  final Phrase phrase;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        tooltip: '${app.text(Say.listen)}: ${app.text(phrase)}',
        style: IconButton.styleFrom(backgroundColor: background, foregroundColor: foreground),
        iconSize: size * 0.55,
        onPressed: () => app.say(phrase),
        icon: const Icon(Icons.volume_up),
      ),
    );
  }
}

/// A big coloured picture with its name, plus a speaker that says the name
/// without opening anything.
class PictureTile extends StatelessWidget {
  const PictureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
    this.caption,
  });

  final IconData icon;
  final Phrase title;
  final Color color;
  final VoidCallback onTap;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final titleStyle = Theme.of(context).textTheme.titleLarge!;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                child: Column(
                  children: [
                    Expanded(
                      // Starts below the speaker button so they never overlap.
                      child: Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: FittedBox(child: Icon(icon, color: Colors.white)),
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption!,
                        textDirection: TextDirection.ltr,
                        style: titleStyle.copyWith(color: Palette.sun, fontSize: 30, height: 1.1),
                      ),
                    Text(
                      app.text(title),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle.copyWith(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(top: 8, end: 8, child: SpeakButton(phrase: title, size: 48)),
        ],
      ),
    );
  }
}

class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: GridView.extent(
          padding: const EdgeInsets.all(16),
          maxCrossAxisExtent: 300,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.86,
          children: children,
        ),
      ),
    );
  }
}
