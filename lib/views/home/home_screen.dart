import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/voice/spoken_option_matcher.dart';
import '../../core/voice/voice_controller.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../packs/my_packs_screen.dart';
import '../profile/profile_screens.dart';
import '../setup/game_setup_screen.dart';

/// The hub every game mode starts from, plus the bottom navigation to Packs,
/// Leaderboards and Profile. [nickname] and [streak] will come from the
/// player's view-model.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.nickname = 'Guest',
    this.streak = 0,
    this.voice,
  });

  static const routeName = '/home';

  final String nickname;
  final int streak;

  /// Listens for a tab or Settings by voice; null disables the mic button.
  final VoiceController? voice;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Lives in State, so the selected tab survives rotation.
  var _tab = 0;

  static const _tabs = [
    (label: 'Home', icon: Icons.home_outlined, selected: Icons.home),
    (label: 'Packs', icon: Icons.style_outlined, selected: Icons.style),
    (
      label: 'Leaderboards',
      icon: Icons.leaderboard_outlined,
      selected: Icons.leaderboard,
    ),
    (label: 'Profile', icon: Icons.person_outline, selected: Icons.person),
  ];

  Future<void> _voiceCommand() async {
    final destinations = [for (final t in _tabs) t.label, 'Settings'];
    String? message;
    try {
      final index = matchSpokenOption(await widget.voice!.hear(), destinations);
      if (!mounted) return;
      if (index == null) {
        message = "Didn't catch that. Say ${destinations.join(', ')}.";
      } else if (index < _tabs.length) {
        setState(() => _tab = index);
      } else {
        context.push(SettingsScreen.routeName);
      }
    } on VoiceException catch (e) {
      message = e.message;
    }
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = widget.voice;
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Quiz Arena' : _tabs[_tab].label),
        actions: [
          ListenableBuilder(
            listenable: voice ?? const AlwaysStoppedAnimation(0),
            builder: (context, _) => IconButton(
              tooltip: 'Voice command',
              icon: Icon(
                voice?.status == VoiceStatus.listening
                    ? Icons.mic
                    : Icons.mic_none,
              ),
              onPressed: voice == null ? null : _voiceCommand,
            ),
          ),
          if (_tab == 3)
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push(SettingsScreen.routeName),
            ),
        ],
      ),
      body: SafeArea(
        child: switch (_tab) {
          0 => _HomeTab(
            nickname: widget.nickname,
            streak: widget.streak,
            onPacks: () => setState(() => _tab = 1),
          ),
          1 => const MyPacksScreen(),
          2 => const LeaderboardsScreen(),
          _ => ProfileTab(nickname: widget.nickname),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selected),
              label: t.label,
            ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.nickname,
    required this.streak,
    required this.onPacks,
  });

  final String nickname;
  final int streak;

  /// Custom pack opens the Packs tab; every other mode opens Game setup.
  final VoidCallback onPacks;

  static const _modes = [
    (icon: Icons.person, title: 'Solo', subtitle: 'Play on your own'),
    (icon: Icons.groups, title: 'Pass-and-play', subtitle: '2–4 players'),
    (
      icon: Icons.sports_kabaddi,
      title: 'Challenge a friend',
      subtitle: 'Beat their score',
    ),
    (icon: Icons.style, title: 'Custom pack', subtitle: 'Your own questions'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Hi, $nickname!', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(Icons.local_fire_department, color: colors.tertiary),
            const SizedBox(width: AppSpacing.xs),
            Text('$streak-day streak', style: text.titleMedium),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          color: colors.primaryContainer,
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: Icon(Icons.today, color: colors.onPrimaryContainer),
            title: const Text('Daily challenge'),
            subtitle: const Text('10 questions, same set for everyone today'),
            textColor: colors.onPrimaryContainer,
            trailing: FilledButton(onPressed: () {}, child: const Text('Play')),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Game modes', style: text.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        // 2 columns on phones, 4 once there's tablet / landscape width.
        LayoutBuilder(
          builder: (context, box) => GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // Fixed tile height so text never overflows, whatever the width.
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: box.maxWidth < 600 ? 2 : 4,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisExtent: 160,
            ),
            children: [
              for (final m in _modes)
                Card.filled(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: m.title == 'Custom pack'
                        ? onPacks
                        : () => context.push(GameSetupScreen.routeName),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        children: [
                          Icon(m.icon, size: 32, color: colors.primary),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            m.title,
                            style: text.titleMedium,
                            maxLines: 2,
                            overflow: .ellipsis,
                          ),
                          Text(
                            m.subtitle,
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
        ),
      ],
    );
  }
}
