import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_scope.dart';
import 'data/app_state.dart';
import 'data/save_store.dart';
import 'game/feedback.dart';
import 'screens/splash_screen.dart';
import 'theme/tide_colors.dart';
import 'theme/tide_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final store = await SaveStore.open();
  final appState = AppState(store);
  TideFeedback.bind(appState);
  runApp(HarborLightsApp(appState: appState));
}

class HarborLightsApp extends StatelessWidget {
  const HarborLightsApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      appState: appState,
      child: MaterialApp(
        title: 'Harbor Lights',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: TideText.family,
          scaffoldBackgroundColor: TideColors.tideNight,
          colorScheme: const ColorScheme.dark(
            primary: TideColors.furnaceAmber,
            surface: TideColors.deepLagoon,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: TideColors.seafoamGreen),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
