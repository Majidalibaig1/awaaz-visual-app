import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/lang.dart';
import '../core/theme.dart';
import '../data/content.dart';
import '../widgets/common.dart';
import 'emergency_screen.dart';
import 'guide_screen.dart';
import 'quiz_screen.dart';

/// Opens [screen], announces it, and silences it when the user comes back.
Future<void> openScreen(BuildContext context, Widget screen, {Phrase? announce}) async {
  final app = AppScope.read(context);
  if (announce != null) app.say(announce);
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  await app.hush();
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppFrame(
      help: Say.home,
      showSpeed: true,
      child: TileGrid(
        children: [
          PictureTile(
            icon: Icons.emergency,
            title: emergencyTitle,
            color: Palette.emergency,
            onTap: () => openScreen(context, const EmergencyScreen(), announce: Say.pickHelp),
          ),
          for (final topic in topics)
            PictureTile(
              icon: topic.icon,
              title: topic.title,
              color: topic.color,
              onTap: () => openScreen(context, TopicScreen(topic: topic), announce: Say.pickGuide),
            ),
          PictureTile(
            icon: Icons.hearing,
            title: learnTitle,
            color: Palette.learn,
            onTap: () => openScreen(context, QuizScreen()),
          ),
        ],
      ),
    );
  }
}

class TopicScreen extends StatelessWidget {
  const TopicScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return AppFrame(
      help: Say.pickGuide,
      color: topic.color,
      icon: topic.icon,
      child: TileGrid(
        children: [
          for (final guide in topic.guides)
            PictureTile(
              icon: guide.icon,
              title: guide.title,
              color: topic.color,
              onTap: () => openScreen(context, GuideScreen(guide: guide, color: topic.color)),
            ),
        ],
      ),
    );
  }
}
