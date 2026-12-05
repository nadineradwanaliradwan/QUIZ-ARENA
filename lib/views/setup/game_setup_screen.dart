import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/fake/fake_categories.dart';
import '../../viewmodels/game_setup_view_model.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  static const routeName = '/setup';

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final _vm = GameSetupViewModel(categories: fakeCategories);

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  // ADDED: what Start does for now (the board link comes later).
  void _start() {
    final config = _vm.buildConfig();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Starting: $config')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final sections = (
          categories: _CategorySection(vm: _vm),
          rows: _RowsSection(vm: _vm),
          preview: _BoardPreview(vm: _vm),
          players: _PlayersSection(vm: _vm), // ADDED
          );

          return Scaffold(
            appBar: AppBar(
                title: const Text('Game Setup')),
            body: SafeArea(
              child: LayoutBuilder(
                  builder: (context, box){
                    if (box.maxWidth < 700) {
                      return ListView(
                        padding : const EdgeInsets.all(AppSpacing.md),
                        children: [
                          sections.categories,
                          sections.rows,
                          sections.preview,
                          sections.players, // ADDED
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(child: ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            sections.categories,
                            sections.rows,
                          ],
                        )),
                        // ADDED: right pane on tablets / landscape.
                        const VerticalDivider(width: 1),
                        Expanded(child: ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            sections.preview,
                            sections.players,
                          ],
                        )),
                      ],
                    );
                  }
              ),
            ),
            // ADDED: Start button pinned at the bottom.
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: FilledButton.icon(
                  onPressed: _vm.canStart ? _start : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start game'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            ),
          );
        }
    );

  }
}


class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}



class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.vm});

  final GameSetupViewModel vm;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final full = !vm.canPickMore;
    return _Section(
      title: 'Categories',
      trailing: Text(
        '${vm.selected.length} / ${GameSetupViewModel.maxCategories} picked',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: full ? colors.primary : colors.onSurfaceVariant),
      ),
      child: GridView(
        shrinkWrap: true,                                  // only as tall as its 5 rows
        physics: const NeverScrollableScrollPhysics(),     // the page scrolls, not the grid
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,                               // 2 columns
          mainAxisExtent: 48,                              // fixed row height
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
        ),
        children: [
          for (final c in vm.categories)
            FilterChip(
              // Full-width label so every chip fills its cell evenly.
              label: SizedBox(
                width: double.infinity,
                child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              selected: vm.isSelected(c),
              onSelected: vm.isSelected(c) || vm.canPickMore
                  ? (_) => vm.toggleCategory(c)
                  : null,
            ),
        ],
      ),
    );
  }
}


class _RowsSection extends StatelessWidget {
  const _RowsSection({required this.vm});

  final GameSetupViewModel vm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Section(
      title: 'Rows',
      child: Column(
        crossAxisAlignment: .start,
        children: [
          SegmentedButton<int>(
            segments: [
              for (final r in GameSetupViewModel.rowOptions)
                ButtonSegment(value: r, label: Text('$r rows')),
            ],
            selected: {vm.rows},
            onSelectionChanged: (s) => vm.setRows(s.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${vm.questionCount} questions', style: text.titleSmall,
          ),

        ],
      ),
    );
  }
}

class _BoardPreview extends StatelessWidget {
  const _BoardPreview({required this.vm});
  final GameSetupViewModel vm;

  @override
  Widget build(BuildContext context){
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final quiz = context.quizColors;
    final picked = vm.selected;

    if(picked.isEmpty){
      return _Section(
          title: 'Board Preview',
          child: Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'Pick categories to see your board',
                  textAlign: .center,
                  style: text.bodyMedium,
                ),
              )
          )
      );
    }

    return _Section(
        title: 'Board Preview',
        child: Row(
          crossAxisAlignment: .start,
          children: [
            for(final c in picked)
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 32,
                          child: Center(
                            child: Text(
                                c.name,
                                style: text.labelMedium,
                                textAlign: .center,
                                maxLines: 2,
                            ),
                          ),
                        ),
                        for (var r = 1; r <= vm.rows; r++)
                          Container(
                            height: 32,
                            margin: const EdgeInsets.only(top: 2),
                            alignment: .center,
                            decoration: BoxDecoration(
                              color: quiz.tile,
                              borderRadius: BorderRadius.circular(AppSpacing.xs),
                            ),
                            child: Text(
                              '${r*100}',

                              style: text.titleMedium?.copyWith(color: quiz.onTile),
                              textAlign: .center,
                            ),
                          )


                      ]
                    ),
                ),

            )

          ]
        ),

    );

  }
}

class _PlayersSection extends StatelessWidget {
  const _PlayersSection({required this.vm});

  final GameSetupViewModel vm;

  @override
  Widget build(BuildContext context) {
    final players = vm.players;
    return _Section(
      title: 'Players',
      trailing: Text(
        '${players.length} / ${GameSetupViewModel.maxPlayers}',
        style: Theme.of(context).textTheme.labelLarge,
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          for (var i = 0; i < players.length; i++)
            Padding(

              key: ObjectKey(players[i]),
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: players[i],
                      textCapitalization: .words,
                      textInputAction: .next,
                      maxLength: 16,
                      decoration: InputDecoration(
                        labelText: 'Player ${i + 1}',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove player ${i + 1}',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: vm.canRemovePlayer
                        ? () => vm.removePlayer(i)
                        : null,
                  ),
                ],
              ),
            ),
          if (vm.canAddPlayer)
            Align(
              alignment: .centerLeft,
              child: TextButton.icon(
                onPressed: vm.addPlayer,
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Add player'),
              ),
            ),
        ],
      ),
    );
  }
}