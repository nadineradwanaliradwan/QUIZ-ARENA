import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/voice/voice_controller.dart';
import 'data/fake/fake_board_repository.dart';
import 'data/local/app_database.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/board_repository.dart';
import 'firebase_options.dart';
import 'viewmodels/auth_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppDatabase.instance;
  final themeController = await ThemeController.load();
  runApp(
    MyApp(
      themeController: themeController,
      voice: VoiceController(),
      boards: FakeBoardRepository(),
      auth: AuthRepository(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.themeController,
    required this.voice,
    required this.boards,
    required this.auth,
  });

  final ThemeController themeController;
  final VoiceController voice;
  final BoardRepository boards;
  final AuthRepository auth;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _auth = AuthViewModel(widget.auth);

  // Built once: rebuilding it on a theme change would reset navigation.
  late final _router = appRouter(
    themeController: widget.themeController,
    voice: widget.voice,
    boards: widget.boards,
    auth: _auth,
  );

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _auth,
      child: ListenableBuilder(
        listenable: widget.themeController,
        builder: (context, _) => MaterialApp.router(
          title: 'Quiz Arena',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.themeController.mode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
