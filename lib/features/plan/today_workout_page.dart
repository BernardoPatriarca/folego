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
import '../../domain/models.dart';
import '../../domain/numbers.dart';
import '../../domain/progression.dart';
import '../cardio/cardio_card.dart';
import 'exercise_image.dart';

class TodayWorkoutPage extends ConsumerWidget {
  const TodayWorkoutPage({super.key, this.date});

  /// Dia do treino (padrão: hoje).
  final DateTime? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime day = date ?? ref.watch(todayProvider);
    final planAsync = ref.watch(planForDateProvider(day));
    final plan = planAsync.value;
    final sets = ref.watch(setsForDateProvider(day)).value ?? const <SetLog>[];
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TREINO DE HOJE'),
        actions: [
          IconButton(
            tooltip: 'Editar ficha',
            icon: const Icon(Icons.edit_note),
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
                    message: 'Nenhum treino na ficha para '
                        '${weekdayNames[day.weekday - 1].toLowerCase()}.',
                    actionLabel: 'Editar ficha',
                    onAction: () => context.push('/mais/ficha'),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      Text(capitalize(fmtDateLong(day)),
                          style: t.bodyMedium?.copyWith(
                              color: FolegoColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(plan.name.toUpperCase(), style: t.headlineSmall),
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
                            'Cardio${plan.cardioLabel == null ? '' : ' · ${plan.cardioLabel}'}'),
                        CardioDayCard(date: day),
                      ],
                      if (plan.items.isNotEmpty) ...[
                        SectionTitle(
                          plan.type == PlanType.cardioCore
                              ? 'Core e flexão'
                              : 'Exercícios',
                          trailing: Text(
                              '${plan.items.where((i) => sets.any((s) => s.planItemId == i.id)).length}'
                              '/${plan.items.length} feitos',
                              style: t.bodySmall),
                        ),
                        for (final item in plan.items) ...[
                          _ItemCard(
                            key: ValueKey('item-${item.id}'),
                            item: item,
                            date: day,
                            sets: [
                              for (final s in sets)
                                if (s.planItemId == item.id) s
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
      ),
    );
  }
}

class _ItemCard extends ConsumerStatefulWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.date,
    required this.sets,
  });

  final PlanItem item;
  final DateTime date;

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
    return item.options.firstWhere((e) => e.id == id,
        orElse: () => item.exercise);
  }

  Future<void> _swap() async {
    final current = _chosen;
    final picked = await showModalBottomSheet<Exercise>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => _SwapSheet(item: item, current: current),
    );
    if (picked == null || picked.id == current.id || !mounted) return;
    if (widget.sets.isNotEmpty) {
      await ref
          .read(planRepositoryProvider)
          .moveSets(widget.date, item.id!, current.id!, picked.id!);
      ref.bumpData();
    }
    setState(() => _chosenId = picked.id);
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
    final maxLogged = widget.sets.fold(0, (m, s) => s.number > m ? s.number : m);
    final rows = [item.sets + _extraSets, maxLogged].reduce((a, b) => a > b ? a : b);
    final done = widget.sets.length >= item.sets;
    final lastByNumber = {for (final s in last?.sets ?? const <SetLog>[]) s.number: s};

    return AppCard(
      color: done ? FolegoColors.surface : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => showExerciseImage(context, ex),
                child: ExerciseImage(ex, size: 60),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(ex.name, style: t.titleMedium)),
                      if (done)
                        const Icon(Icons.check_circle,
                            color: FolegoColors.lime, size: 20,
                            semanticLabel: 'Exercício feito'),
                    ]),
                    if (isSub)
                      Text('no lugar de ${item.exercise.name}',
                          style: t.bodySmall
                              ?.copyWith(color: FolegoColors.bold)),
                    const SizedBox(height: 2),
                    Text(
                      [
                        item.prescription,
                        if (item.restSec != null)
                          'descanso ${_fmtRest(item.restSec!)}',
                      ].join(' · '),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (item.note != null) ...[
            const SizedBox(height: 6),
            Text(item.note!, style: t.bodySmall),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  last == null
                      ? 'Primeira vez neste exercício.'
                      : 'Última (${fmtDateShort(last.date)}): '
                          '${_fmtSession(last.sets, ex.unit)}',
                  style: t.bodySmall
                      ?.copyWith(color: FolegoColors.textSecondary),
                ),
              ),
              if (item.substitutes.isNotEmpty)
                TextButton.icon(
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: const Text('Trocar'),
                  onPressed: _swap,
                ),
            ],
          ),
          if (advice != null) ...[
            const SizedBox(height: 4),
            _AdviceLine(advice),
          ],
          const SizedBox(height: 8),
          for (var n = 1; n <= rows; n++)
            _SetRow(
              key: ValueKey('set-${item.id}-${ex.id}-$n'),
              number: n,
              unit: ex.unit,
              existing: byNumber[n],
              hint: byNumber[n] == null ? lastByNumber[n] : null,
              suggestedLoad: advice?.nextLoadKg,
              onSave: (load, reps) async {
                await ref.read(planRepositoryProvider).saveSet(
                      date: widget.date,
                      planItemId: item.id,
                      exerciseId: ex.id!,
                      number: n,
                      loadKg: load,
                      reps: reps,
                    );
                ref.bumpData();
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
            child: TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Série extra'),
              onPressed: () => setState(() => _extraSets++),
            ),
          ),
        ],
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
  final reps = sets.map((s) => '${fmtNum(s.reps, decimals: 0)}$suffix').join(' · ');
  final loads = sets.map((s) => s.loadKg).whereType<double>().toSet();
  if (loads.isEmpty) return reps;
  if (loads.length == 1) return '${fmtNum(loads.first)} kg × $reps';
  return sets
      .map((s) => '${s.loadKg == null ? 'PC' : fmtNum(s.loadKg)}×'
          '${fmtNum(s.reps, decimals: 0)}')
      .join(' · ');
}

class _AdviceLine extends StatelessWidget {
  const _AdviceLine(this.advice);
  final ProgressionAdvice advice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: FolegoColors.lime.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.trending_up, color: FolegoColors.lime, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              advice.nextLoadKg == null
                  ? advice.message
                  : '${advice.message} Sugestão: ${fmtNum(advice.nextLoadKg)} kg.',
              style: const TextStyle(color: FolegoColors.lime, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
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
    this.suggestedLoad,
  });

  final int number;
  final ExerciseUnit unit;
  final SetLog? existing;

  /// Mesma série da última sessão (aparece como dica nos campos).
  final SetLog? hint;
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
    final load = _load.text.trim().isEmpty ? hintLoad : parseDecimal(_load.text);
    final reps = parseDecimal(_reps.text) ?? widget.hint?.reps;
    if (reps == null || reps <= 0) {
      showMessage(context,
          'Informe ${widget.unit == ExerciseUnit.seconds ? 'os segundos' : 'as repetições'} da série ${widget.number}.');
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

  @override
  Widget build(BuildContext context) {
    final saved = widget.existing != null && !_dirty;
    final hintLoad = widget.suggestedLoad ?? widget.hint?.loadKg;
    final secs = widget.unit == ExerciseUnit.seconds;

    InputDecoration deco(String label, String? hint, String suffix) =>
        InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintStyle: TextStyle(
              color: FolegoColors.textSecondary.withValues(alpha: 0.55)),
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('${widget.number}',
                style: numberStyle(18,
                    color: saved
                        ? FolegoColors.lime
                        : FolegoColors.textSecondary)),
          ),
          Expanded(
            child: TextField(
              key: Key('carga-${widget.number}'),
              controller: _load,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
              ],
              textInputAction: TextInputAction.next,
              style: const TextStyle(fontFeatures: tabular),
              decoration: deco('Carga',
                  hintLoad == null ? 'peso corp.' : numToField(hintLoad), 'kg'),
              onChanged: (_) => setState(() => _dirty = true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: Key('reps-${widget.number}'),
              controller: _reps,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              style: const TextStyle(fontFeatures: tabular),
              decoration: deco(secs ? 'Tempo' : 'Reps',
                  widget.hint == null ? null : numToField(widget.hint!.reps),
                  secs ? 's' : ''),
              onChanged: (_) => setState(() => _dirty = true),
              onSubmitted: (_) => _save(),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: saved
                ? 'Série ${widget.number} lançada (segure para apagar)'
                : 'Lançar série ${widget.number}',
            icon: Icon(saved ? Icons.check_circle : Icons.check_circle_outline,
                color: saved ? FolegoColors.lime : FolegoColors.textSecondary),
            onPressed: _save,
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
          ),
        ],
      ),
    );
  }
}

class _SwapSheet extends StatelessWidget {
  const _SwapSheet({required this.item, required this.current});
  final PlanItem item;
  final Exercise current;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('TROCAR ${item.exercise.name.toUpperCase()}',
                style: t.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Text('Substitutos em ordem de preferência.',
                style: t.bodySmall),
          ),
          for (final (i, e) in item.options.indexed)
            ListTile(
              leading: ExerciseImage(e, size: 48),
              title: Text(e.name),
              subtitle: Text(i == 0 ? 'Principal' : '$iª opção'),
              trailing: e.id == current.id
                  ? const Icon(Icons.check, color: FolegoColors.lime)
                  : null,
              onTap: () => Navigator.pop(context, e),
            ),
        ],
      ),
    );
  }
}
