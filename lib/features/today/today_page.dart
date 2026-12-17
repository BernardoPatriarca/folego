// Aba Hoje: plano do dia, progresso, sequência e cardio.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/compliance.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../cardio/cardio_card.dart';
import '../logging/log_request.dart';
import '../plan/exercise_image.dart';
import '../plan/swap_sheet.dart';
import 'goal_sheet.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final goalsAsync = ref.watch(goalsForDateProvider(today));
    final day = ref.watch(dayProvider(today)).value;
    final streak = ref.watch(streakProvider).value ?? 0;
    final profile = ref.watch(profileProvider).value;
    final goals = goalsAsync.value ?? const <GoalView>[];
    final compliance = dayCompliance(
      goals.map((g) => (done: g.goal.done, target: g.goal.target)),
    );
    final rest = day?.rest ?? false;

    final logged = goals.where((g) => g.goal.isLogged).length;

    return Scaffold(
      appBar: screenAppBar(
        subtitle: capitalize(fmtDateLong(today)),
        title: profile == null
            ? 'Hoje'
            : 'Bora, ${profile.name.split(' ').first}',
        actions: [
          HeaderAction(
            tooltip: 'Cronômetro',
            icon: Icons.timer_outlined,
            onPressed: () => context.push('/mais/cronometro'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async => ref.bumpData(),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                sliver: SliverList.list(
                  children: [
                    _Header(
                      streak: streak,
                      compliance: compliance,
                      goals: goals,
                    ),
                    if (rest) ...[
                      const SizedBox(height: 12),
                      _RestBanner(
                        onUndo: () async {
                          await ref
                              .read(workoutRepositoryProvider)
                              .setRest(today, false);
                          ref.bumpData();
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    _PlanCard(date: today),
                    const SizedBox(height: 12),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    'Metas do dia',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontSize: 15),
                                  ),
                                ),
                              ),
                              if (goals.isNotEmpty)
                                Semantics(
                                  label: '$logged de ${goals.length} lançadas',
                                  excludeSemantics: true,
                                  child: InfoChip(
                                    '$logged de ${goals.length}',
                                    tone: ChipTone.accent,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (goalsAsync.isLoading && !goalsAsync.hasValue)
                            const LoadingView()
                          else if (goals.isEmpty)
                            EmptyState(
                              icon: Icons.flag_outlined,
                              message: rest
                                  ? 'Dia de descanso. Recuperar também é treino.'
                                  : 'Nenhuma meta para hoje. Planeje agora: '
                                        'o app sugere a meta pela regra de ouro.',
                            )
                          else
                            for (var i = 0; i < goals.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              _GoalTile(goals[i]),
                            ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverList.list(
                  children: [
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar exercício'),
                      onPressed: () => showGoalSheet(context, date: today),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.copy_all_outlined, size: 18),
                            label: const Text('Copiar plano de ontem'),
                            onPressed: () =>
                                _copyYesterday(context, ref, today),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.bedtime_outlined, size: 18),
                            label: Text(
                              rest ? 'Descansando' : 'Dia de descanso',
                            ),
                            onPressed: rest
                                ? null
                                : () async {
                                    await ref
                                        .read(workoutRepositoryProvider)
                                        .setRest(today, true);
                                    ref.bumpData();
                                    if (context.mounted) {
                                      showMessage(
                                        context,
                                        'Dia de descanso marcado. A sequência continua.',
                                        icon: Icons.bedtime,
                                      );
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SectionTitle('Cardio do dia'),
                    CardioDayCard(date: today),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyYesterday(
    BuildContext context,
    WidgetRef ref,
    DateTime today,
  ) async {
    final rule = await ref.read(goldenRuleProvider.future);
    final n = await ref
        .read(workoutRepositoryProvider)
        .copyPlan(addDays(today, -1), today, rule);
    ref.bumpData();
    if (!context.mounted) return;
    showMessage(
      context,
      n == 0
          ? 'Nada para copiar: ontem não teve plano (ou já está tudo aqui).'
          : n == 1
          ? '1 meta copiada de ontem.'
          : '$n metas copiadas de ontem.',
      icon: Icons.copy_all,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.streak,
    required this.compliance,
    required this.goals,
  });

  final int streak;
  final double? compliance;
  final List<GoalView> goals;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: BigStat(
              label: 'Sequência',
              value: '$streak',
              unit: streak == 1 ? 'dia' : 'dias',
              color: FolegoColors.ember,
              semanticsLabel:
                  'Sequência atual, $streak ${streak == 1 ? 'dia' : 'dias'} ativos',
            ),
          ),
          Container(width: 1, height: 56, color: FolegoColors.border),
          const SizedBox(width: 16),
          Expanded(
            child: BigStat(
              label: 'Cumprimento',
              value: compliance == null
                  ? '–'
                  : fmtNum(compliance! * 100, decimals: 0),
              unit: compliance == null ? null : '%',
              semanticsLabel: compliance == null
                  ? 'Cumprimento do dia: nada lançado ainda'
                  : 'Cumprimento do dia, ${fmtPct(compliance)}',
              footer: compliance == null
                  ? Text(
                      goals.isEmpty ? 'sem plano' : 'nada lançado',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ProgressBar(compliance!),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card do treino da ficha para hoje (abre a tela do treino).
class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planForDateProvider(date)).value;
    final sets = ref.watch(setsForDateProvider(date)).value ?? const [];
    final t = Theme.of(context).textTheme;
    final weekday = weekdayNames[date.weekday - 1];
    if (plan == null) {
      return AppCard(
        onTap: () => context.push('/mais/ficha'),
        child: Row(
          children: [
            const Icon(
              Icons.event_note_outlined,
              color: FolegoColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Sem treino na ficha para $weekday.')),
            const Icon(Icons.chevron_right),
          ],
        ),
      );
    }
    final rest = plan.type == PlanType.rest;
    final swapped = swapLabel(plan, date);
    final done = plan.items
        .where((i) => sets.any((s) => s.planItemId == i.id))
        .length;
    final total = plan.dailyGoal;
    return AppCard(
      highlight: true,
      onTap: rest ? null : () => context.push('/treino'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Único lugar do app com caixa alta: o rótulo do destaque.
          Text(
            'Treino de hoje · $weekday'.toUpperCase(),
            style: const TextStyle(
              fontFamily: bodyFont,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: FolegoColors.accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            plan.name,
            style: t.headlineSmall?.copyWith(fontSize: 26, height: 1.15),
          ),
          if (swapped != null) ...[
            const SizedBox(height: 2),
            Text(
              swapped,
              style: t.bodySmall?.copyWith(color: FolegoColors.accentStrong),
            ),
          ],
          const SizedBox(height: 2),
          Text(
            rest
                ? 'Descanso. Recuperar também é treino.'
                : [
                    if (plan.type == PlanType.cardioCore &&
                        plan.cardioLabel != null)
                      'cardio ${plan.cardioLabel}',
                    done >= total && total > 0
                        ? 'meta de $total batida ✓'
                        : '$done/$total exercícios (meta)',
                  ].join(' · '),
            style: t.bodyMedium?.copyWith(
              color: FolegoColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          if (!rest && total > 0) ...[
            const SizedBox(height: 10),
            ProgressBar((done / total).clamp(0, 1).toDouble()),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!rest)
                FilledButton(
                  onPressed: () => context.push('/treino'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: bodyFont,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Começar treino'),
                ),
              FilledButton.tonalIcon(
                key: const Key('trocar-treino'),
                onPressed: () => showSwapSheet(context, date),
                icon: const Icon(Icons.swap_horiz, size: 20),
                label: const Text(
                  'Trocar',
                  semanticsLabel: 'Trocar treino de hoje',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: FolegoColors.surfaceHighest,
                  foregroundColor: FolegoColors.text,
                  minimumSize: const Size(48, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: bodyFont,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RestBanner extends StatelessWidget {
  const _RestBanner({required this.onUndo});
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.bedtime, color: FolegoColors.accent),
          const SizedBox(width: 12),
          const Expanded(child: Text('Dia de descanso planejado.')),
          TextButton(onPressed: onUndo, child: const Text('Desmarcar')),
        ],
      ),
    );
  }
}

class _GoalTile extends ConsumerWidget {
  const _GoalTile(this.view);
  final GoalView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = view.goal;
    final e = view.exercise;
    final done = g.done ?? 0;
    final c = goalCompliance(g.done, g.target) ?? 0;
    final t = Theme.of(context).textTheme;
    final label =
        '${e.name}: ${fmtNum(done, decimals: 0)} de '
        '${fmtExercise(g.target, e.unit)}'
        '${g.bold ? ', meta ousada' : ''}'
        '${g.isLogged ? ', lançado' : ', não lançado'}';

    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ref
              .read(logRequestProvider.notifier)
              .request(LogRequest(exerciseId: e.id, date: view.date));
          context.go('/lancar');
        },
        onLongPress: () => _menu(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              ExerciseImage(e, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          e.name,
                          style: t.titleMedium?.copyWith(fontSize: 15),
                        ),
                        if (g.bold) const BoldTag(),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      [
                        '${g.isLogged ? fmtNum(done, decimals: 0) : '–'} / '
                            '${fmtExercise(g.target, e.unit)}',
                        if (g.sets != null) '${g.sets} séries',
                        if (g.effort != null) 'esforço ${g.effort}/10',
                        if (!g.isLogged) 'toque para lançar',
                        if (c >= 1) 'meta cumprida',
                      ].join(' · '),
                      style: t.bodySmall,
                    ),
                    if (g.isLogged && c < 1) ...[
                      const SizedBox(height: 6),
                      ProgressBar(c, height: 4),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SquareCheck(checked: c >= 1),
              SizedBox(
                width: 36,
                child: IconButton(
                  tooltip: 'Opções',
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_vert,
                    size: 20,
                    color: FolegoColors.textFaint,
                  ),
                  onPressed: () => _menu(context, ref),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar meta'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            if (view.goal.isLogged)
              ListTile(
                leading: const Icon(Icons.undo),
                title: const Text('Desfazer lançamento'),
                onTap: () => Navigator.pop(ctx, 'clear'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remover do plano'),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    final repo = ref.read(workoutRepositoryProvider);
    switch (action) {
      case 'edit':
        await showGoalSheet(context, date: view.date, existing: view);
      case 'clear':
        final ok = await confirmDialog(
          context,
          title: 'Desfazer lançamento?',
          message:
              'O realizado de ${view.exercise.name} volta a ficar em '
              'branco. A meta continua no plano.',
          confirmLabel: 'Desfazer',
        );
        if (!ok) return;
        await repo.clearDone(view.goal.id!);
        ref.bumpData();
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: 'Remover ${view.exercise.name}?',
          message: 'A meta e o lançamento deste dia serão apagados.',
        );
        if (!ok) return;
        final snapshot = await repo.deleteGoal(view.goal.id!);
        ref.bumpData();
        if (context.mounted) {
          showUndoSnack(
            context,
            '${view.exercise.name} removido do plano.',
            () async {
              await repo.restoreGoal(snapshot);
              ref.bumpData();
            },
          );
        }
    }
  }
}
