import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'data/local/app_database.dart';
import 'views/auth/auth_screens.dart';
import 'views/game/board_screen.dart';
import 'views/game/question_screen.dart';
import 'views/game/results_screen.dart';
import 'views/home/home_screen.dart';
import 'views/profile/profile_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance;
  final themeController = await ThemeController.load();
  runApp(MyApp(themeController: themeController));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) => MaterialApp(
        title: 'Quiz Arena',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeController.mode,
        routes: {
          LoginScreen.routeName: (_) => const LoginScreen(),
          RegisterScreen.routeName: (_) => const RegisterScreen(),
          ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
          HomeScreen.routeName: (_) => const HomeScreen(),
          SettingsScreen.routeName: (_) =>
              SettingsScreen(themeController: themeController),
          GameBoardScreen.routeName: (_) => const GameBoardScreen(),
          QuestionScreen.routeName: (_) => const QuestionScreen(),
          ResultsScreen.routeName: (_) => const ResultsScreen(),
        },
      ),
    );
  }
}
