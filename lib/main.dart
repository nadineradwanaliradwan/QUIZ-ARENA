import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/voice/voice_controller.dart';
import 'data/fake/fake_board_repository.dart';
import 'data/local/app_database.dart';
import 'data/models/game_config.dart';
import 'data/repositories/board_repository.dart';
import 'views/auth/auth_screens.dart';
import 'views/game/board_screen.dart';
import 'views/game/game_screen.dart';
import 'views/game/question_screen.dart';
import 'views/game/results_screen.dart';
import 'views/home/home_screen.dart';
import 'views/profile/profile_screens.dart';
import 'views/setup/game_setup_screen.dart'; // ADDED

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance;
  final themeController = await ThemeController.load();
  runApp(
    MyApp(
      themeController: themeController,
      voice: VoiceController(),
      boards: FakeBoardRepository(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.themeController,
    required this.voice,
    required this.boards,
  });

  final ThemeController themeController;
  final VoiceController voice;
  final BoardRepository boards;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) => MaterialApp(
        title: 'Quiz Arena',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeController.mode,
        initialRoute: GameSetupScreen.routeName, // ADDED (temporary, remove before commit)
        routes: {
          LoginScreen.routeName: (_) => const LoginScreen(),
          RegisterScreen.routeName: (_) => const RegisterScreen(),
          ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
          HomeScreen.routeName: (_) => HomeScreen(voice: voice),
          SettingsScreen.routeName: (_) =>
              SettingsScreen(themeController: themeController),
          GameBoardScreen.routeName: (_) => const GameBoardScreen(),
          QuestionScreen.routeName: (_) => QuestionScreen(voice: voice),
          ResultsScreen.routeName: (_) => const ResultsScreen(),
          GameSetupScreen.routeName: (_) => const GameSetupScreen(), // ADDED
          GameScreen.routeName: (context) => GameScreen(
            config: ModalRoute.of(context)!.settings.arguments! as GameConfig,
            boards: boards,
            voice: voice,
          ),
        },
      ),
    );
  }
}