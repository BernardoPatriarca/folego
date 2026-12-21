// Treino de hoje: o treino da ficha para o dia da semana, com troca por
// substituto, lançamento de carga/reps por série, referência da última vez
// e sugestão de aumento de carga.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/dates.dart';
import '../../domain/day_sets.dart';
import '../../domain/models.dart';
import '../../domain/numbers.dart';
import '../../domain/progression.dart';
import '../cardio/cardio_card.dart';
import '../timer/timer_widgets.dart';
import '../timer/workout_timer.dart';
import 'exercise_image.dart';
import 'swap_sheet.dart';

class TodayWorkoutPage extends ConsumerWidget {
  const TodayWorkoutPage({super.key, this.date});

  /// Dia do treino (padrão: hoje).
  final DateTime? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final DateTime day = date ?? today;
    final isToday = day == today;
    final dayLabel = isToday ? 'Treino de hoje' : 'Treino de ${fmtDateShort(day)}';
    final planAsync = ref.watch(planForDateProvider(day));
    final plan = planAsync.value;
    final sets = ref.watch(setsForDateProvider(day)).value ?? const <SetLog>[];
    final t = Theme.of(context).textTheme;
    final split = splitDaySets(plan?.items ?? const [], sets);
    final doneItems = split.done;
    final extras = _extraItems(ref, plan, split.extras);

    return KeepAwake(
      child: Scaffold(
        bottomNavigationBar: const RestBar(),
        appBar: screenAppBar(
          subtitle: plan == null || plan.items.isEmpty
              ? capitalize(fmtDateLong(day))
              : '$dayLabel · $doneItems de ${plan.dailyGoal}',
          title: plan?.name ?? dayLabel,
          actions: [
            HeaderAction(
              key: const Key('treino-outro-dia'),
              tooltip: 'Ver ou corrigir outro dia',
              icon: Icons.calendar_month,
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(2020),
                  lastDate: today,
                  helpText: 'VER OU CORRIGIR O TREINO DE',
                );
                if (picked == null || !context.mounted) return;
                context.pushReplacement('/treino', extra: dateOnly(picked));
              },
            ),
            HeaderAction(
              tooltip: isToday ? 'Trocar treino de hoje' : 'Trocar treino do dia',
              icon: Icons.swap_horiz,
              onPressed: () => showSwapSheet(context, day),
            ),
            HeaderAction(
              tooltip: 'Editar ficha',
              icon: Icons.edit_note,
              onPressed: () => context.push('/mais/ficha'),
            ),
          ],
        ),
        body: SafeArea(
          child: planAsync.isLoading && !planAsync.hasValue
              ? const LoadingView()
              : plan == null
              ? EmptyState(
                  icon: Icons.event_note_outlined,
                  message:
                      'Nenhum treino na ficha para '
                      '${weekdayNames[day.weekday - 1].toLowerCase()}.',
                  actionLabel: 'Editar ficha',
                  onAction: () => context.push('/mais/ficha'),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 32),
                  children: [
                    if (plan.items.isNotEmpty)
                      Text(capitalize(fmtDateLong(day)), style: t.bodySmall),
                    if (!isToday)
                      Text(
                        'Dia anterior: corrija a carga ou as reps e toque no ✓ '
                        'para salvar.',
                        style: t.bodySmall?.copyWith(color: FolegoColors.ember),
                      ),
                    if (swapLabel(plan, day) case final swapped?)
                      Text(
                        swapped,
                        style: t.bodySmall?.copyWith(
                          color: FolegoColors.accentStrong,
                        ),
                      ),
                    if (plan.note != null) ...[
                      const SizedBox(height: 6),
                      Text(plan.note!, style: t.bodySmall),
                    ],
                    if (plan.type == PlanType.rest) ...[
                      const SizedBox(height: 16),
                      const EmptyState(
                        icon: Icons.bedtime_outlined,
                        message: 'Dia de descanso. Recuperar também é treino.',
                      ),
                    ],
                    if (plan.type == PlanType.cardioCore) ...[
                      SectionTitle(
                        'Cardio${plan.cardioLabel == null ? '' : ' · ${plan.cardioLabel}'}',
                      ),
                      CardioDayCard(date: day),
                    ],
                    if (plan.items.isNotEmpty) ...[
                      SectionTitle(
                        plan.type == PlanType.cardioCore
                            ? 'Core e flexão'
                            : 'Exercícios',
                        trailing: _GoalCounter(
                          done: doneItems,
                          goal: plan.dailyGoal,
                        ),
                      ),
                      for (final (i, item) in plan.items.indexed) ...[
                        _ItemCard(
                          key: ValueKey('item-${item.id}'),
                          item: item,
                          date: day,
                          nextName: _nextPending(plan.items, i, split),
                          sets: split.perItem[i],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                    if (extras.isNotEmpty) ...[
                      SectionTitle(
                        plan.items.isEmpty
                            ? 'Feito neste dia'
                            : 'Também feito neste dia',
                      ),
                      for (final (item, exSets, loose) in extras) ...[
                        _ItemCard(
                          key: ValueKey('extra-${exSets.first.exerciseId}'),
                          item: item,
                          date: day,
                          sets: exSets,
                          loose: loose,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                    if (sets.isEmpty) ...[
                      const SizedBox(height: 8),
                      _MarkTrained(date: day),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

final _markedProvider = FutureProvider.family<bool, DateTime>((
  ref,
  date,
) async {
  ref.watch(dataRevisionProvider);
  final days = await ref.watch(workoutRepositoryProvider).markedDays();
  return days.contains(date);
});

/// "Treinei, mas não lancei": para não perder a sequência quando esquecer de
/// marcar. Some quando o dia tem séries lançadas (aí já conta).
class _MarkTrained extends ConsumerWidget {
  const _MarkTrained({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marked = ref.watch(_markedProvider(date)).value ?? false;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: SwitchListTile(
        key: const Key('marcar-treinado'),
        value: marked,
        title: const Text('Treinei neste dia'),
        subtitle: const Text(
          'Sem lançar as séries. Conta na sequência e nos dias de treino.',
        ),
        onChanged: (v) async {
          await ref.read(workoutRepositoryProvider).setTrained(date, v);
          ref.bumpData();
        },
      ),
    );
  }
}

/// Próximo exercício da lista (depois de [index], dando a volta) que ainda
/// não teve todas as séries lançadas.
String? _nextPending(List<PlanItem> items, int index, DaySets split) {
  for (var k = 1; k < items.length; k++) {
    final it = items[(index + k) % items.length];
    final logged = split.perItem[(index + k) % items.length];
    if (logged.length >= it.sets) continue;
    final exId = logged.firstOrNull?.exerciseId;
    return it.options
        .firstWhere((e) => e.id == exId, orElse: () => it.exercise)
        .name;
  }
  return null;
}

/// Exercícios feitos no dia que não estão na ficha mostrada (a ficha mudou
/// ou o dia foi trocado depois): cartões com o item original da ficha, se
/// ainda existir, ou só o exercício ("solto", sem meta).
List<(PlanItem, List<SetLog>, bool)> _extraItems(
  WidgetRef ref,
  WorkoutPlan? plan,
  Map<int, List<SetLog>> extras,
) {
  if (extras.isEmpty) return const [];
  final exercises = ref.watch(exercisesProvider).value;
  final plans = ref.watch(plansProvider).value;
  if (exercises == null || plans == null) return const [];
  final out = <(PlanItem, List<SetLog>, bool)>[];
  for (final MapEntry(key: exId, value: exSets) in extras.entries) {
    final ex = exercises.where((e) => e.id == exId).firstOrNull;
    if (ex == null) continue;
    final itemId = exSets.first.planItemId;
    final origin = [
      for (final p in plans) ...p.items,
    ].where((i) => i.id != null && i.id == itemId).firstOrNull;
    if (origin != null && origin.options.any((e) => e.id == exId)) {
      out.add((origin, exSets, false));
      continue;
    }
    final maxN = exSets.fold(0, (m, s) => s.number > m ? s.number : m);
    out.add((
      PlanItem(
        id: itemId,
        planId: origin?.planId ?? plan?.id ?? 0,
        exercise: ex,
        sets: maxN,
        incrementKg: origin?.incrementKg ?? 2.5,
      ),
      exSets,
      true,
    ));
  }
  return out;
}

/// "3/5 feitos" (verde ao bater a meta; o que passa da meta é bônus).
class _GoalCounter extends StatelessWidget {
  const _GoalCounter({required this.done, required this.goal});
  final int done;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final hit = goal > 0 && done >= goal;
    final bonus = done - goal;
    return InfoChip(
      hit
          ? 'meta batida${bonus > 0 ? ' +$bonus' : ''} ✓'
          : '$done/$goal feitos',
      tone: hit ? ChipTone.accent : ChipTone.neutral,
    );
  }
}

class _ItemCard extends ConsumerStatefulWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.date,
    required this.sets,
    this.nextName,
    this.loose = false,
  });

  final PlanItem item;

  /// Exercício feito fora da ficha atual, sem meta para mostrar.
  final bool loose;
  final DateTime date;

  /// Próximo exercício pendente (para o texto do descanso).
  final String? nextName;

  /// Séries já lançadas hoje para este item.
  final List<SetLog> sets;

  @override
  ConsumerState<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<_ItemCard> {
  int? _chosenId;
  int _extraSets = 0;

  PlanItem get item => widget.item;

  /// Exercício feito: o das séries lançadas, a escolha da tela ou o principal.
  Exercise get _chosen {
    final logged = widget.sets.firstOrNull?.exerciseId;
    final id = logged ?? _chosenId ?? item.exercise.id;
    return item.options.firstWhere(
      (e) => e.id == id,
      orElse: () => item.exercise,
    );
  }

  Future<void> _choose(Exercise picked) async {
    final current = _chosen;
    if (picked.id == current.id) return;
    if (widget.sets.isNotEmpty) {
      await ref
          .read(planRepositoryProvider)
          .moveSets(
            widget.date,
            widget.sets.first.planItemId,
            current.id!,
            picked.id!,
          );
      ref.bumpData();
    }
    if (mounted) setState(() => _chosenId = picked.id);
  }

  /// Descanso automático depois de lançar uma série nova.
  Future<void> _startRest(Exercise ex, int number) async {
    // Corrigindo um dia anterior: sem cronômetro.
    if (widget.date != ref.read(todayProvider)) return;
    final cfg = await ref.read(timerSettingsProvider.future);
    if (!cfg.autoRest) return;
    final total = number > item.sets ? number : item.sets;
    final next = number < item.sets
        ? 'Próxima: série ${number + 1} de $total · ${ex.name}'
        : widget.nextName != null
        ? 'Próximo exercício: ${widget.nextName}'
        : 'Todos os exercícios da lista lançados.';
    await ref
        .read(restTimerProvider.notifier)
        .start(item.restSec ?? 90, next: next);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ex = _chosen;
    final isSub = ex.id != item.exercise.id;
    final last = ref.watch(lastSessionProvider((ex.id!, widget.date))).value;
    final advice = last == null
        ? null
        : progressionAdvice(
            lastSets: last.sets,
            plannedSets: item.sets,
            repsMax: item.repsMax,
            incrementKg: item.incrementKg,
            unit: ex.unit,
          );
    final byNumber = {for (final s in widget.sets) s.number: s};
    final maxLogged = widget.sets.fold(
      0,
      (m, s) => s.number > m ? s.number : m,
    );
    final rows = [
      item.sets + _extraSets,
      maxLogged,
    ].reduce((a, b) => a > b ? a : b);
    final done = widget.sets.length >= item.sets;
    final lastByNumber = {
      for (final s in last?.sets ?? const <SetLog>[]) s.number: s,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => showExerciseImage(context, ex),
                child: ExerciseImage(ex, size: 72),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ex.name,
                            style: t.titleLarge?.copyWith(fontSize: 20),
                          ),
                        ),
                        if (done)
                          const Icon(
                            Icons.check_circle,
                            color: FolegoColors.accent,
                            size: 20,
                            semanticLabel: 'Exercício feito',
                          ),
                      ],
                    ),
                    if (isSub)
                      Text(
                        'no lugar de ${item.exercise.name}',
                        style: t.bodySmall?.copyWith(
                          color: FolegoColors.accentStrong,
                        ),
                      ),
                    const SizedBox(height: 4),
                    if (widget.loose)
                      Text('Fora da ficha atual', style: t.bodySmall)
                    else ...[
                      Text('Meta', style: t.bodySmall),
                      Text(
                        [
                          item.prescription,
                          if (item.restSec != null)
                            'descanso ${_fmtRest(item.restSec!)}',
                        ].join(' · '),
                        style: t.titleSmall?.copyWith(fontSize: 15),
                      ),
                    ],
                    if (advice?.nextLoadKg != null) ...[
                      const SizedBox(height: 8),
                      InfoChip(
                        'Suba para ${fmtNum(advice!.nextLoadKg)} kg',
                        icon: Icons.emoji_events_outlined,
                        tone: ChipTone.ember,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.note != null) ...[
            const SizedBox(height: 8),
            Text(item.note!, style: t.bodySmall),
          ],
          if (advice != null) ...[
            const SizedBox(height: 8),
            Text(advice.message, style: t.bodySmall),
          ],
          const SizedBox(height: 8),
          Text(
            last == null
                ? 'Primeira vez neste exercício.'
                : 'Última (${fmtDateShort(last.date)}): '
                      '${_fmtSession(last.sets, ex.unit)}',
            style: t.bodySmall,
          ),
          const SizedBox(height: 12),
          const _SetHeader(),
          for (var n = 1; n <= rows; n++)
            _SetRow(
              key: ValueKey('set-${item.id}-${ex.id}-$n'),
              number: n,
              unit: ex.unit,
              existing: byNumber[n],
              hint: byNumber[n] == null ? lastByNumber[n] : null,
              lastRef: lastByNumber[n],
              suggestedLoad: advice?.nextLoadKg,
              timerTitle: ex.name,
              targetSec: (lastByNumber[n]?.reps ?? item.repsMin ?? 30).round(),
              onSave: (load, reps) async {
                final isNew = byNumber[n] == null;
                await ref
                    .read(planRepositoryProvider)
                    .saveSet(
                      date: widget.date,
                      planItemId: item.id,
                      exerciseId: ex.id!,
                      number: n,
                      loadKg: load,
                      reps: reps,
                    );
                ref.bumpData();
                if (isNew) await _startRest(ex, n);
              },
              onDelete: () async {
                await ref
                    .read(planRepositoryProvider)
                    .deleteSet(widget.date, ex.id!, n);
                ref.bumpData();
              },
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _extraSets++),
              child: const Text('+ Série extra'),
            ),
          ),
          if (item.substitutes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Faça este ou:', style: t.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final o in item.options)
                  ChoiceChip(
                    key: ValueKey('opcao-${item.id}-${o.id}'),
                    label: Text(o.name),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    selected: o.id == ex.id,
                    onSelected: (_) => _choose(o),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Cabeçalho da grade de séries: nº, carga, reps, última, ✓.
class _SetHeader extends StatelessWidget {
  const _SetHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: bodyFont,
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      color: FolegoColors.textFaint,
    );
    return const ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            SizedBox(width: 34, child: Text('#', style: style)),
            Expanded(flex: 4, child: Text('Carga', style: style)),
            SizedBox(width: 6),
            Expanded(flex: 4, child: Text('Reps', style: style)),
            SizedBox(width: 6),
            Expanded(flex: 3, child: Text('Última', style: style)),
            SizedBox(width: 44),
          ],
        ),
      ),
    );
  }
}

String _fmtRest(int sec) {
  if (sec < 60) return '$sec s';
  final m = sec ~/ 60, s = sec % 60;
  return s == 0 ? '$m min' : '$m min $s s';
}

/// "40 kg × 10 · 10 · 9" (ou "12 · 11 · 10" com o peso do corpo).
String _fmtSession(List<SetLog> sets, ExerciseUnit unit) {
  if (sets.isEmpty) return '–';
  final suffix = unit == ExerciseUnit.seconds ? ' s' : '';
  final reps = sets
      .map((s) => '${fmtNum(s.reps, decimals: 0)}$suffix')
      .join(' · ');
  final loads = sets.map((s) => s.loadKg).whereType<double>().toSet();
  if (loads.isEmpty) return reps;
  if (loads.length == 1) return '${fmtNum(loads.first)} kg × $reps';
  return sets
      .map(
        (s) =>
            '${s.loadKg == null ? 'PC' : fmtNum(s.loadKg)}×'
            '${fmtNum(s.reps, decimals: 0)}',
      )
      .join(' · ');
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.number,
    required this.unit,
    required this.onSave,
    required this.onDelete,
    this.existing,
    this.hint,
    this.lastRef,
    this.suggestedLoad,
    this.timerTitle = '',
    this.targetSec = 30,
  });

  /// Para exercícios por tempo: nome no cronômetro e alvo inicial.
  final String timerTitle;
  final int targetSec;

  final int number;
  final ExerciseUnit unit;
  final SetLog? existing;

  /// Mesma série da última sessão (aparece como dica nos campos).
  final SetLog? hint;

  /// Mesma série da última sessão (coluna "Última").
  final SetLog? lastRef;
  final double? suggestedLoad;
  final Future<void> Function(double? load, double reps) onSave;
  final Future<void> Function() onDelete;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  final _load = TextEditingController();
  final _reps = TextEditingController();
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(_SetRow old) {
    super.didUpdateWidget(old);
    if (!_dirty &&
        (old.existing?.loadKg != widget.existing?.loadKg ||
            old.existing?.reps != widget.existing?.reps)) {
      _fill();
    }
  }

  void _fill() {
    _load.text = numToField(widget.existing?.loadKg);
    _reps.text = numToField(widget.existing?.reps);
  }

  @override
  void dispose() {
    _load.dispose();
    _reps.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final hintLoad = widget.suggestedLoad ?? widget.hint?.loadKg;
    final load = _load.text.trim().isEmpty
        ? hintLoad
        : parseDecimal(_load.text);
    final reps = parseDecimal(_reps.text) ?? widget.hint?.reps;
    if (reps == null || reps <= 0) {
      showMessage(
        context,
        'Informe ${widget.unit == ExerciseUnit.seconds ? 'os segundos' : 'as repetições'} da série ${widget.number}.',
      );
      return;
    }
    if (load != null && load < 0) return;
    FocusScope.of(context).unfocus();
    await widget.onSave(load == 0 ? null : load, reps);
    if (!mounted) return;
    setState(() {
      _dirty = false;
      _load.text = numToField(load == 0 ? null : load);
      _reps.text = numToField(reps);
    });
  }

  Future<void> _runTimer() async {
    final secs = await showExecutionTimer(
      context,
      title: widget.timerTitle,
      targetSec: widget.targetSec,
    );
    if (secs == null || !mounted) return;
    setState(() {
      _reps.text = '$secs';
      _dirty = true;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.existing != null && !_dirty;
    final hintLoad = widget.suggestedLoad ?? widget.hint?.loadKg;
    final secs = widget.unit == ExerciseUnit.seconds;
    final fieldBg = saved ? FolegoColors.accentSoft : FolegoColors.surfaceHigh;
    final fieldFg = saved ? FolegoColors.accentStrong : FolegoColors.text;
    final ref = widget.lastRef;
    final refText = ref == null
        ? '–'
        : secs
        ? '${fmtNum(ref.reps, decimals: 0)} s'
        : ref.loadKg == null
        ? fmtNum(ref.reps, decimals: 0)
        : '${fmtNum(ref.loadKg)}×${fmtNum(ref.reps, decimals: 0)}';

    InputDecoration deco(
      String? hint,
      String suffix, {
      Widget? action,
    }) => InputDecoration(
      hintText: hint,
      suffixText: action == null && suffix.isNotEmpty ? suffix : null,
      suffixIcon: action,
      suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      filled: true,
      fillColor: fieldBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: FolegoColors.accent, width: 1.5),
      ),
      hintStyle: numberStyle(17, color: FolegoColors.textFaint),
      suffixStyle: const TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        color: FolegoColors.textSecondary,
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: saved
                      ? FolegoColors.accentSoft
                      : FolegoColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.number}',
                  style: TextStyle(
                    fontFamily: bodyFont,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: tabular,
                    color: saved
                        ? FolegoColors.accentStrong
                        : FolegoColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Semantics(
              label: 'Carga da série ${widget.number}, em kg',
              child: TextField(
                key: Key('carga-${widget.number}'),
                controller: _load,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                textInputAction: TextInputAction.next,
                textAlign: TextAlign.center,
                style: numberStyle(17, color: fieldFg),
                decoration: deco(
                  hintLoad == null ? '–' : numToField(hintLoad),
                  '',
                ),
                onChanged: (_) => setState(() => _dirty = true),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 4,
            child: Semantics(
              label: secs
                  ? 'Tempo da série ${widget.number}, em segundos'
                  : 'Repetições da série ${widget.number}',
              child: TextField(
                key: Key('reps-${widget.number}'),
                controller: _reps,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                textAlign: TextAlign.center,
                style: numberStyle(17, color: fieldFg),
                decoration: deco(
                  widget.hint == null ? null : numToField(widget.hint!.reps),
                  secs ? 's' : '',
                  action: secs
                      ? IconButton(
                          key: Key('cronometro-${widget.number}'),
                          tooltip: 'Cronometrar série ${widget.number}',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.play_circle_fill,
                            color: FolegoColors.accent,
                          ),
                          onPressed: _runTimer,
                        )
                      : null,
                ),
                onChanged: (_) => setState(() => _dirty = true),
                onSubmitted: (_) => _save(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: Semantics(
              label: ref == null
                  ? 'Sem referência da última vez'
                  : 'Última vez: $refText',
              excludeSemantics: true,
              child: Container(
                height: 40,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: FolegoColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    refText,
                    style: const TextStyle(
                      fontFamily: bodyFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFeatures: tabular,
                      color: FolegoColors.textFaint,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Tooltip(
              message: saved
                  ? 'Série ${widget.number} lançada (segure para apagar)'
                  : 'Lançar série ${widget.number}',
              child: Semantics(
                button: true,
                label: saved
                    ? 'Série ${widget.number} lançada (segure para apagar)'
                    : 'Lançar série ${widget.number}',
                excludeSemantics: true,
                child: InkResponse(
                  radius: 24,
                  onTap: _save,
                  onLongPress: widget.existing == null
                      ? null
                      : () async {
                          await widget.onDelete();
                          if (mounted) {
                            setState(() {
                              _dirty = false;
                              _load.clear();
                              _reps.clear();
                            });
                          }
                        },
                  child: SizedBox(
                    height: 48,
                    child: Center(child: SquareCheck(checked: saved)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
