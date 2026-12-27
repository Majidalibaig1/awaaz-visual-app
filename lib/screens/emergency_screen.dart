import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../data/content.dart';
import '../widgets/common.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppFrame(
      help: Say.pickHelp,
      color: Palette.emergency,
      icon: Icons.emergency,
      child: TileGrid(
        children: [
          for (final line in helplines)
            PictureTile(
              icon: line.icon,
              title: line.title,
              caption: line.number,
              color: Palette.emergency,
              onTap: () => _confirm(context, line),
            ),
        ],
      ),
    );
  }

  /// A stray touch must not ring a helpline, so calling takes a second press.
  Future<void> _confirm(BuildContext context, Helpline line) async {
    final app = AppScope.read(context);
    app.say(line.confirm);
    final call = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Palette.card,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(line.icon, size: 110, color: Palette.emergency),
              Text(
                line.number,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _RoundButton(
                    icon: Icons.close,
                    label: app.text(Say.cancel),
                    color: Palette.no,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  _RoundButton(
                    icon: Icons.call,
                    label: app.text(Say.call),
                    color: Palette.yes,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await app.hush();
    if (call != true) return;
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: line.number));
    } catch (e) {
      debugPrint('Could not open the dialler: $e');
    }
    if (!opened) app.say(Say.callFailed);
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 96,
      child: IconButton(
        tooltip: label,
        iconSize: 52,
        onPressed: onTap,
        style: IconButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
        icon: Icon(icon),
      ),
    );
  }
}
