import 'package:go_router/go_router.dart';

import '../data/models/game_config.dart';
import '../data/repositories/board_repository.dart';
import '../viewmodels/auth_view_model.dart';
import '../views/auth/auth_screens.dart';
import '../views/challenges/challenges_screen.dart';
import '../views/game/game_screen.dart';
import '../views/home/home_screen.dart';
import '../views/packs/pack_editor_screen.dart';
import '../views/profile/profile_screens.dart';
import '../views/setup/game_setup_screen.dart';
import 'theme/theme_controller.dart';
import 'voice/voice_controller.dart';

/// Every screen's path, in one place. The app opens on Login (`/`), or
/// straight on Home when a player is still signed in from last time.
///
/// Screens use `context.go` to replace the stack (guest to Home, logout,
/// Results to Home) and `context.push` to open a page with a back arrow.
/// Packs, Leaderboards and Profile are Home tabs, not routes. Board, Question
/// and Results are phases of [GameScreen], so Back can't reopen a finished
/// game.
GoRouter appRouter({
  required ThemeController themeController,
  required VoiceController voice,
  required BoardRepository boards,
  required AuthViewModel auth,
}) => GoRouter(
  // ponytail: read once at launch; the Splash screen (#3) can take this over.
  initialLocation: auth.isSignedIn
      ? HomeScreen.routeName
      : LoginScreen.routeName,
  routes: [
    GoRoute(
      path: LoginScreen.routeName,
      builder: (_, _) => const LoginScreen(),
    ),
    GoRoute(
      path: RegisterScreen.routeName,
      builder: (_, _) => const RegisterScreen(),
    ),
    GoRoute(
      path: ForgotPasswordScreen.routeName,
      builder: (_, _) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: HomeScreen.routeName,
      builder: (_, _) => HomeScreen(voice: voice, nickname: auth.nickname),
    ),
    GoRoute(
      path: SettingsScreen.routeName,
      builder: (_, _) => SettingsScreen(themeController: themeController),
    ),
    GoRoute(
      path: ChallengesScreen.routeName,
      builder: (_, _) => const ChallengesScreen(),
    ),
    GoRoute(
      path: PackEditorScreen.routeName,
      builder: (_, _) => const PackEditorScreen(),
    ),
    GoRoute(
      path: GameSetupScreen.routeName,
      builder: (_, _) => const GameSetupScreen(),
    ),
    GoRoute(
      path: GameScreen.routeName,
      // Game setup pushes the config it built as `extra`.
      builder: (_, state) => GameScreen(
        config: state.extra! as GameConfig,
        boards: boards,
        voice: voice,
      ),
    ),
  ],
);
