import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';

/// The hub every game mode starts from, plus the bottom navigation to Packs,
/// Leaderboards and Profile. Layout only for now: [nickname] and [streak]
/// will come from the player's view-model, and the tiles get wired to Game
/// Setup when it lands.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.themeController,
    this.nickname = 'Guest',
    this.streak = 0,
  });

  static const routeName = '/home';

  final ThemeController themeController;
  final String nickname;
  final int streak;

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Quiz Arena' : _tabs[_tab].label),
        actions: [
          IconButton(
            tooltip: 'Voice command',
            icon: const Icon(Icons.mic_none),
            // ponytail: no-op until speech recognition is wired (Role 3).
            onPressed: () {},
          ),
          // Temporary: moves to the Settings screen when Profile is built.
          IconButton(
            tooltip: 'Switch theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.themeController.setMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _tab == 0
            ? _HomeTab(nickname: widget.nickname, streak: widget.streak)
            : Center(child: Text('${_tabs[_tab].label} coming soon')),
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
  const _HomeTab({required this.nickname, required this.streak});

  final String nickname;
  final int streak;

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
                    // Wired to Game Setup when that screen lands.
                    onTap: () {},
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
