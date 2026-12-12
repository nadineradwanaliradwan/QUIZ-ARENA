import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../viewmodels/auth_view_model.dart';
import '../auth/auth_screens.dart';
import '../challenges/challenges_screen.dart';

/// Body of Home's Profile tab: avatar, nickname, stats and links to match
/// history and challenges. The numbers will come from the player's
/// view-model, and Match history gets wired when its screen lands.
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    this.nickname = 'Guest',
    this.totalGames = 0,
    this.accuracy = 0,
    this.bestStreak = 0,
  });

  final String nickname;
  final int totalGames;

  /// Share of correct answers, 0–1.
  final double accuracy;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final stats = [
      (icon: Icons.sports_esports, label: 'Games', value: '$totalGames'),
      (
        icon: Icons.track_changes,
        label: 'Accuracy',
        value: '${(accuracy * 100).round()}%',
      ),
      (
        icon: Icons.local_fire_department,
        label: 'Best streak',
        value: '$bestStreak',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(
              nickname.isEmpty ? '?' : nickname[0].toUpperCase(),
              style: text.headlineLarge,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(nickname, style: text.headlineSmall, textAlign: .center),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            for (final s in stats)
              Expanded(
                child: Card.filled(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        Icon(s.icon, color: colors.primary),
                        const SizedBox(height: AppSpacing.xs),
                        Text(s.value, style: text.titleLarge),
                        Text(
                          s.label,
                          style: text.bodySmall,
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Match history'),
                trailing: const Icon(Icons.chevron_right),
                // Wired to the History screen when it lands.
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.sports_kabaddi),
                title: const Text('Challenges'),
                subtitle: const Text('Sent and received'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(ChallengesScreen.routeName),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Theme, voice and notification preferences, plus logout.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.themeController});

  static const routeName = '/settings';

  final ThemeController themeController;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ponytail: in-memory only; saved alongside the theme once voice (Role 3)
  // and notifications actually read them.
  var _readAloud = true;
  var _voiceInput = true;
  final _notify = {
    'Friend challenges': true,
    'Challenge results': true,
    'Daily challenge reminder': true,
    'Streak about to end': true,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget header(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Text(title, style: text.titleSmall),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          children: [
            header('Appearance'),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark theme'),
              value: isDark,
              onChanged: (on) => widget.themeController.setMode(
                on ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
            header('Voice'),
            SwitchListTile(
              secondary: const Icon(Icons.record_voice_over_outlined),
              title: const Text('Read questions aloud'),
              value: _readAloud,
              onChanged: (on) => setState(() => _readAloud = on),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.mic_none),
              title: const Text('Answer by voice'),
              value: _voiceInput,
              onChanged: (on) => setState(() => _voiceInput = on),
            ),
            header('Notifications'),
            for (final e in _notify.entries)
              SwitchListTile(
                secondary: const Icon(Icons.notifications_none),
                title: Text(e.key),
                value: e.value,
                onChanged: (on) => setState(() => _notify[e.key] = on),
              ),
            const Divider(height: AppSpacing.xl),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              // Clears the stack so Back can't return to a logged-out session.
              onTap: () async {
                await context.read<AuthViewModel>().signOut();
                if (context.mounted) context.go(LoginScreen.routeName);
              },
            ),
          ],
        ),
      ),
    );
  }
}
