import 'package:material_ui/material_ui.dart';

import 'core/app_state.dart';
import 'core/lang.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';
import 'screens/language_screen.dart';

class AwaazApp extends StatelessWidget {
  const AwaazApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: Builder(
        builder: (context) {
          final app = AppScope.of(context);
          return MaterialApp(
            title: 'Awaaz',
            debugShowCheckedModeBanner: false,
            locale: app.lang.locale,
            supportedLocales: [for (final l in AppLang.values) l.locale],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTheme(app.lang),
            home: app.chosenLang == null ? const LanguageScreen() : const HomeScreen(),
          );
        },
      ),
    );
  }
}
