import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/goals/goals_cubit.dart';
import '../../cubit/library/library_state.dart' show LoadStatus;
import '../../l10n/app_localizations.dart';
import '../../models/reading_goal.dart';
import '../../widgets/animations.dart';
import '../../widgets/state_views.dart';
import '../auth/auth_widgets.dart' show translateError;

/// Вкладка 3 — цели чтения и прогресс.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GoalsCubit, GoalsState>(
      listenWhen: (a, b) => a.actionErrorId != b.actionErrorId && b.actionErrorKey != null,
      listener: (context, state) => showSnack(context, state.actionErrorKey!, error: true),
      builder: (context, state) {
        final cubit = context.read<GoalsCubit>();
        return Scaffold(
          appBar: AppBar(title: Text(context.tr('goals_title'))),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => _addGoal(context),
            icon: const Icon(Icons.flag),
            label: Text(context.tr('add_goal')),
          ),
          body: switch (state.status) {
            LoadStatus.loading => const LoadingView(),
            LoadStatus.failure => ErrorView(messageKey: state.errorKey, onRetry: cubit.retry),
            LoadStatus.success => ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                children: [
                  _SummaryCard(books: state.booksThisYear, pages: state.pagesThisYear),
                  const SizedBox(height: 8),
                  if (state.goals.isEmpty)
                    const SizedBox(
                      height: 320,
                      child: EmptyView(icon: Icons.flag_outlined, titleKey: 'goals_empty', subtitleKey: 'goals_empty_hint'),
                    )
                  else
                    for (var i = 0; i < state.goals.length; i++)
                      FadeSlideIn(index: i, child: _GoalCard(progress: state.goals[i])),
                ],
              ),
          },
        );
      },
    );
  }

  Future<void> _addGoal(BuildContext context) async {
    final cubit = context.read<GoalsCubit>();
    final result = await showDialog<_NewGoal>(context: context, builder: (_) => const _AddGoalDialog());
    if (result != null) {
      cubit.addGoal(title: result.title, type: result.type, target: result.target, year: result.year);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.books, required this.pages});

  final int books;
  final int pages;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Column(
            children: [
              Icon(icon, color: cs.onPrimaryContainer),
              const SizedBox(height: 4),
              Text(value, style: tt.headlineSmall?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold)),
              Text(label,
                  style: tt.labelMedium?.copyWith(color: cs.onPrimaryContainer), textAlign: TextAlign.center),
            ],
          ),
        );
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(context.tr('this_year', args: {'year': '${DateTime.now().year}'}),
                style: tt.titleMedium?.copyWith(color: cs.onPrimaryContainer)),
            const SizedBox(height: 12),
            Row(
              children: [
                stat(Icons.menu_book, '$books', context.tr('books_finished')),
                stat(Icons.auto_stories, '$pages', context.tr('pages_read')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final goal = progress.goal;
    final tt = Theme.of(context).textTheme;
    final unit = context.tr(goal.type == GoalType.books ? 'unit_books' : 'unit_pages');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(progress.achieved ? Icons.emoji_events : Icons.flag,
                    color: progress.achieved ? Colors.amber : Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(goal.title, style: tt.titleMedium)),
                IconButton(
                  tooltip: context.tr('delete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirm(context),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${goal.year} • $unit', style: tt.labelMedium),
                  const SizedBox(height: 8),
                  AnimatedProgressBar(value: progress.fraction, height: 10, color: progress.achieved ? Colors.green : null),
                  const SizedBox(height: 6),
                  Text(
                    progress.achieved
                        ? context.tr('goal_achieved')
                        : context.tr('goal_progress', args: {'current': '${progress.current}', 'target': '${goal.target}'}),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final cubit = context.read<GoalsCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('delete_goal_title')),
        content: Text(progress.goal.title),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(c.tr('cancel'))),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(c.tr('delete'), style: TextStyle(color: Theme.of(c).colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok == true) cubit.deleteGoal(progress.goal.id);
  }
}

class _NewGoal {
  const _NewGoal(this.title, this.type, this.target, this.year);

  final String title;
  final GoalType type;
  final int target;
  final int year;
}

class _AddGoalDialog extends StatefulWidget {
  const _AddGoalDialog();

  @override
  State<_AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<_AddGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController();
  late final TextEditingController _year = TextEditingController(text: '${DateTime.now().year}');
  GoalType _type = GoalType.books;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _year.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('add_goal')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: InputDecoration(labelText: context.tr('goal_name')),
                validator: (v) => translateError(context, Validators.required(v)),
              ),
              const SizedBox(height: 12),
              SegmentedButton<GoalType>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: GoalType.books, label: Text(context.tr('unit_books'))),
                  ButtonSegment(value: GoalType.pages, label: Text(context.tr('unit_pages'))),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _target,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: context.tr('goal_target')),
                validator: (v) => translateError(context, Validators.integer(v, min: 1, max: 100000)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _year,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: context.tr('goal_year')),
                validator: (v) => translateError(context, Validators.integer(v, min: 2000, max: 2100)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('cancel'))),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_NewGoal(
                _title.text.trim(),
                _type,
                int.parse(_target.text.trim()),
                int.parse(_year.text.trim()),
              ));
            }
          },
          child: Text(context.tr('save')),
        ),
      ],
    );
  }
}
