// Aba Evolução: gráfico de qualquer métrica, cards do mês e linha do tempo
// de recordes (os "dividendos").
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/body.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../body/metric_info.dart';
import '../plan/exercise_image.dart';

/// Chave da métrica: `treinos`, `ex:<id>`, `carga:<id>`, `cardio` ou
/// `body:<métrica>`.
typedef MetricKey = String;

enum Period {
  w4('4 sem', 28),
  m3('3 meses', 91),
  m6('6 meses', 182),
  y1('1 ano', 365),
  all('Tudo', null);

  const Period(this.label, this.days);
  final String label;
  final int? days;
}

/// Dias de treino: com séries da ficha, cardio ou marcados como treinados.
final trainingDaysProvider = FutureProvider<Set<DateTime>>((ref) async {
  ref.watch(dataRevisionProvider);
  final sets = await ref.watch(planRepositoryProvider).trainingDates();
  final cardio = await ref.watch(cardioRepositoryProvider).all();
  final marked = await ref.watch(workoutRepositoryProvider).markedDays();
  return {
    ...sets.map(dateOnly),
    ...cardio.map((c) => dateOnly(c.date)),
    ...marked,
  };
});

/// Dias de força (séries da ficha) e de cardio, separados para o calendário.
final trainingKindsProvider =
    FutureProvider<({Set<DateTime> strength, Set<DateTime> cardio})>((
      ref,
    ) async {
      ref.watch(dataRevisionProvider);
      final sets = await ref.watch(planRepositoryProvider).trainingDates();
      final cardio = await ref.watch(cardioRepositoryProvider).all();
      final marked = await ref.watch(workoutRepositoryProvider).markedDays();
      return (
        strength: {...sets.map(dateOnly), ...marked},
        cardio: {...cardio.map((c) => dateOnly(c.date))},
      );
    });

/// Soma semanal (com semanas vazias como zero, até a semana atual).
List<(DateTime, double)> _weekly(
  Map<DateTime, double> byWeek,
  DateTime today,
  bool sunday,
) {
  if (byWeek.isEmpty) return const [];
  final out = <(DateTime, double)>[];
  var cursor = byWeek.keys.reduce((a, b) => a.isBefore(b) ? a : b);
  final last = weekStart(today, startsOnSunday: sunday);
  while (!cursor.isAfter(last)) {
    out.add((cursor, byWeek[cursor] ?? 0));
    cursor = addDays(cursor, 7);
  }
  return out;
}

final progressSeriesProvider =
    FutureProvider.family<List<(DateTime, double)>, MetricKey>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      if (key == 'treinos') {
        final sunday = await ref.watch(weekStartsOnSundayProvider.future);
        final days = await ref.watch(trainingDaysProvider.future);
        final byWeek = <DateTime, double>{};
        for (final d in days) {
          final w = weekStart(d, startsOnSunday: sunday);
          byWeek[w] = (byWeek[w] ?? 0) + 1;
        }
        return _weekly(byWeek, ref.watch(todayProvider), sunday);
      }
      if (key.startsWith('ex:')) {
        return ref
            .watch(workoutRepositoryProvider)
            .exerciseSeries(int.parse(key.substring(3)));
      }
      if (key.startsWith('carga:')) {
        return ref
            .watch(planRepositoryProvider)
            .loadSeries(int.parse(key.substring(6)));
      }
      if (key == 'cardio') {
        final sunday = await ref.watch(weekStartsOnSundayProvider.future);
        final all = await ref.watch(cardioRepositoryProvider).all();
        if (all.isEmpty) return const [];
        final byWeek = <DateTime, double>{};
        for (final c in all) {
          final w = weekStart(c.date, startsOnSunday: sunday);
          byWeek[w] = (byWeek[w] ?? 0) + c.session.durationMin;
        }
        // Semanas sem cardio entram como zero, até a semana atual.
        return _weekly(byWeek, ref.watch(todayProvider), sunday);
      }
      final metric = key.substring(5);
      final list = await ref.watch(assessmentsProvider.future);
      final profile = await ref.watch(profileProvider.future);
      return [
        for (final a in list.reversed)
          if (metricValue(a, metric, profile) case final v?) (a.date, v),
      ];
    });

/// Exercícios com séries de carga registradas (ficha de treino).
final exercisesWithSetsProvider = FutureProvider<Set<int>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).exercisesWithSets();
});

/// Volume (reps e segundos), tonelagem e recordes do mês atual e do anterior.
final monthCardsProvider =
    FutureProvider<
      ({
        double reps,
        double prevReps,
        double secs,
        double prevSecs,
        double tons,
        double prevTons,
        int records,
      })
    >((ref) async {
      ref.watch(dataRevisionProvider);
      final today = ref.watch(todayProvider);
      final repo = ref.watch(workoutRepositoryProvider);
      final start = monthStart(today);
      final prevStart = DateTime(start.year, start.month - 1);
      final end = DateTime(start.year, start.month + 1, 0);
      final cur = await repo.statementGoals(start, end);
      final prev = await repo.statementGoals(prevStart, addDays(start, -1));
      double sum(List list, ExerciseUnit u) =>
          list.where((g) => g.unit == u).fold(0.0, (s, g) => s + (g.done ?? 0));
      final plan = ref.watch(planRepositoryProvider);
      final tons = await plan.tonnage(start, end);
      final prevTons = await plan.tonnage(prevStart, addDays(start, -1));
      final records = (await ref.watch(recordsProvider.future))
          .where((r) => !r.record.date.isBefore(start))
          .length;
      return (
        reps: sum(cur, ExerciseUnit.reps),
        prevReps: sum(prev, ExerciseUnit.reps),
        secs: sum(cur, ExerciseUnit.seconds),
        prevSecs: sum(prev, ExerciseUnit.seconds),
        tons: tons,
        prevTons: prevTons,
        records: records,
      );
    });

class ProgressPage extends ConsumerStatefulWidget {
  const ProgressPage({super.key});

  @override
  ConsumerState<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends ConsumerState<ProgressPage> {
  MetricKey? _metric;
  Period _period = Period.m3;

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(exercisesProvider).value ?? const [];
    final types = ref.watch(measureTypesProvider).value ?? const [];
    final withSets = ref.watch(exercisesWithSetsProvider).value ?? const {};
    final options = <(MetricKey, String, String)>[
      ('treinos', 'Dias de treino por semana', 'dias'),
      for (final e in exercises.where((e) => e.active))
        ('ex:${e.id}', e.name, e.unit.short),
      for (final e in exercises.where((e) => withSets.contains(e.id)))
        ('carga:${e.id}', '${e.name} · carga máx.', 'kg'),
      ('cardio', 'Cardio (min/semana)', 'min'),
      for (final m in chartableMetrics(types.where((t) => t.active).toList()))
        ('body:${m.key}', m.label, m.unit),
    ];
    _metric ??= options.isEmpty ? null : options.first.$1;
    final selected =
        options.where((o) => o.$1 == _metric).firstOrNull ??
        (options.isEmpty ? null : options.first);

    return Scaffold(
      appBar: screenAppBar(
        title: 'Evolução',
        actions: [
          TextButton(
            onPressed: () => context.push('/extrato'),
            style: TextButton.styleFrom(
              backgroundColor: FolegoColors.accentSoft,
              foregroundColor: FolegoColors.accent,
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(
                fontFamily: bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Extrato'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
          children: [
            const _MonthCards(),
            const SizedBox(height: 12),
            const _WeeklyBars(),
            const SizedBox(height: 12),
            const _TrainingCalendar(),
            const SectionTitle('Gráfico'),
            if (selected != null) ...[
              DropdownButtonFormField<MetricKey>(
                initialValue: selected.$1,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Métrica'),
                items: [
                  for (final o in options)
                    DropdownMenuItem(value: o.$1, child: Text(o.$2)),
                ],
                onChanged: (v) => setState(() => _metric = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in Period.values)
                    ChoiceChip(
                      label: Text(p.label),
                      showCheckmark: false,
                      selected: _period == p,
                      onSelected: (_) => setState(() => _period = p),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _ChartCard(
                metric: selected.$1,
                label: selected.$2,
                unit: selected.$3,
                period: _period,
              ),
            ],
            const SectionTitle('Recordes · os dividendos'),
            const _RecordsTimeline(),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends ConsumerWidget {
  const _ChartCard({
    required this.metric,
    required this.label,
    required this.unit,
    required this.period,
  });

  final MetricKey metric;
  final String label;
  final String unit;
  final Period period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(progressSeriesProvider(metric));
    final today = ref.watch(todayProvider);
    final all = async.value;
    if (all == null) {
      return const AppCard(child: SizedBox(height: 220, child: LoadingView()));
    }
    final from = period.days == null ? null : addDays(today, -period.days!);
    final data = [
      for (final p in all)
        if (from == null || !p.$1.isBefore(from)) p,
    ];
    if (data.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.show_chart,
          message: all.isEmpty
              ? 'Sem dados de $label ainda. Lance para ver a evolução.'
              : 'Sem dados de $label neste período.',
        ),
      );
    }
    final decimals = metric.startsWith('body:') || metric.startsWith('carga:')
        ? 1
        : 0;
    final first = data.first.$1;
    final spots = [
      for (final p in data)
        FlSpot(p.$1.difference(first).inDays.toDouble(), p.$2),
    ];
    final ys = data.map((p) => p.$2);
    var minY = ys.reduce((a, b) => a < b ? a : b);
    var maxY = ys.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY).abs() * 0.15 + (maxY == minY ? 1 : 0);
    minY = (minY - pad).clamp(0, double.infinity).toDouble();
    maxY = maxY + pad;
    final spanX = spots.last.x;
    final last = data.last;
    final delta = data.length > 1 ? last.$2 - data.first.$2 : null;
    final u = unit.isEmpty ? '' : ' $unit';

    final semantics =
        'Gráfico de $label, ${data.length} pontos, de '
        '${fmtDate(data.first.$1)} a ${fmtDate(last.$1)}. Último valor '
        '${fmtNum(last.$2, decimals: decimals)}$u'
        '${delta == null ? '' : ', variação no período ${fmtSigned(delta, decimals: decimals)}$u'}.';

    return AppCard(
      child: Semantics(
        label: semantics,
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BigStat(
              label: 'Último · ${fmtDateShort(last.$1)}',
              value: fmtNum(last.$2, decimals: decimals),
              unit: unit,
              size: 30,
              footer: delta == null
                  ? null
                  : VariationText(
                      delta: delta,
                      unit: unit,
                      decimals: decimals,
                      suffix: ' no período',
                    ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: spanX == 0 ? 1 : spanX,
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: FolegoColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        getTitlesWidget: (v, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            fmtNum(v, decimals: maxY - minY < 10 ? 1 : 0),
                            style: _axis,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: spanX <= 0 ? 1 : (spanX / 3).ceilToDouble(),
                        getTitlesWidget: (v, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            fmtDateShort(addDays(first, v.round())),
                            style: _axis,
                          ),
                        ),
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => FolegoColors.surfaceHigh,
                      getTooltipItems: (spots) => [
                        for (final s in spots)
                          LineTooltipItem(
                            '${fmtDateShort(addDays(first, s.x.round()))}\n'
                            '${fmtNum(s.y, decimals: decimals)}$u',
                            const TextStyle(
                              color: FolegoColors.text,
                              fontFeatures: tabular,
                            ),
                          ),
                      ],
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      color: FolegoColors.accent,
                      barWidth: 2.5,
                      isCurved: spots.length > 2,
                      preventCurveOverShooting: true,
                      dotData: FlDotData(
                        show: spots.length <= 30,
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: 3,
                          color: FolegoColors.accent,
                          strokeWidth: 2,
                          strokeColor: FolegoColors.surface,
                        ),
                      ),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _axis = TextStyle(
  fontFamily: bodyFont,
  fontSize: 11,
  color: FolegoColors.textFaint,
  fontFeatures: tabular,
);

/// Dias de treino por semana (últimas 8), semana atual em destaque.
class _WeeklyBars extends ConsumerWidget {
  const _WeeklyBars();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(progressSeriesProvider('treinos')).value;
    final t = Theme.of(context).textTheme;
    final title = Text(
      'Dias de treino por semana',
      style: t.titleSmall?.copyWith(fontSize: 15),
    );
    if (all == null) {
      return AppCard(child: Column(children: [title, const LoadingView()]));
    }
    final weeks = all.length > 8 ? all.sublist(all.length - 8) : all;
    if (weeks.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const EmptyState(
              icon: Icons.bar_chart,
              message: 'Sem dias de treino ainda.',
            ),
          ],
        ),
      );
    }
    final maxY = weeks.map((w) => w.$2).fold(0.0, (a, b) => a > b ? a : b);
    final semantics =
        'Dias de treino por semana, últimas ${weeks.length} '
        'semanas: ${weeks.map((w) => fmtNum(w.$2, decimals: 0)).join(', ')}. '
        'Semana atual: ${fmtNum(weeks.last.$2, decimals: 0)}.';
    return AppCard(
      child: Semantics(
        label: semantics,
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: 16),
            SizedBox(
              height: 130,
              child: BarChart(
                BarChartData(
                  maxY: maxY < 7 ? 7 : maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      bottom: BorderSide(color: FolegoColors.border),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (v, meta) {
                          final i = v.round();
                          if (i < 0 || i >= weeks.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              fmtDateShort(weeks[i].$1),
                              style: _axis.copyWith(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => FolegoColors.surfaceHighest,
                      getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                        '${fmtNum(rod.toY, decimals: 0)} '
                        '${rod.toY == 1 ? 'dia' : 'dias'}',
                        const TextStyle(
                          color: FolegoColors.text,
                          fontFamily: bodyFont,
                          fontWeight: FontWeight.w600,
                          fontFeatures: tabular,
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (final (i, w) in weeks.indexed)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: w.$2,
                            width: 16,
                            color: i == weeks.length - 1
                                ? FolegoColors.accent
                                : FolegoColors.barMuted,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Calendário do mês com os dias de treino marcados.
class _TrainingCalendar extends ConsumerWidget {
  const _TrainingCalendar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kinds = ref.watch(trainingKindsProvider).value;
    final sunday = ref.watch(weekStartsOnSundayProvider).value ?? false;
    final today = ref.watch(todayProvider);
    if (kinds == null) return const SizedBox(height: 200, child: LoadingView());
    final first = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final lead = first
        .difference(weekStart(first, startsOnSunday: sunday))
        .inDays;
    final heads = sunday
        ? const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S']
        : const ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
    bool strengthOn(int d) =>
        kinds.strength.contains(DateTime(today.year, today.month, d));
    bool cardioOn(int d) =>
        kinds.cardio.contains(DateTime(today.year, today.month, d));
    final trained = [
      for (var d = 1; d <= daysInMonth; d++)
        if (strengthOn(d) || cardioOn(d)) d,
    ];
    final t = Theme.of(context).textTheme;

    Widget cell(int d) {
      final date = DateTime(today.year, today.month, d);
      final strength = strengthOn(d);
      final cardio = !strength && cardioOn(d);
      final isToday = date == today;
      final future = date.isAfter(today);
      final (bg, fg) = strength
          ? (FolegoColors.accent, FolegoColors.onAccent)
          : cardio
          ? (FolegoColors.accentSoft, FolegoColors.accent)
          : future
          ? (Colors.transparent, FolegoColors.textFaint)
          : (FolegoColors.surfaceHigh, FolegoColors.textSecondary);
      return Semantics(
        label:
            '$d'
            '${strength
                ? ', treino de força'
                : cardio
                ? ', cardio'
                : ''}'
            '${strength && cardioOn(d) ? ' e cardio' : ''}'
            '${isToday ? ', hoje' : ''}',
        button: !future,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey('cal-$d'),
          borderRadius: BorderRadius.circular(10),
          onTap: future ? null : () => context.push('/treino', extra: date),
          child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: FolegoColors.ember, width: 1.5)
                : null,
          ),
          child: Text(
            '$d',
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: tabular,
              color: fg,
            ),
          ),
        ),
        ),
      );
    }

    Widget legend(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: t.bodySmall),
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '${capitalize(fmtMonthYear(today))} · '
                '${trained.length} ${trained.length == 1 ? 'dia' : 'dias'} de treino',
                style: t.titleSmall?.copyWith(fontSize: 15),
              ),
              ExcludeSemantics(
                child: Wrap(
                  spacing: 8,
                  children: [
                    legend(FolegoColors.accent, 'força'),
                    legend(FolegoColors.accentSoft, 'cardio'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.3,
            children: [
              for (final h in heads)
                Center(
                  child: Text(
                    h,
                    style: t.labelSmall?.copyWith(
                      color: FolegoColors.textFaint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (var d = 1; d <= daysInMonth; d++) cell(d),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Dia de treino = séries da ficha, cardio ou dia marcado como '
            'treinado. Toque num dia para ver ou corrigir o treino.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MonthCards extends ConsumerWidget {
  const _MonthCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(monthCardsProvider).value;
    final streak = ref.watch(streakProvider).value ?? 0;
    if (m == null) return const LoadingView();

    Widget card(
      String label,
      String value,
      String unit,
      double? prev,
      double cur,
      String semantics, {
      int decimals = 0,
      Color color = FolegoColors.text,
    }) {
      final delta = prev == null ? null : cur - prev;
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: FolegoColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: BigStat(
          label: label,
          value: value,
          unit: unit,
          size: 26,
          color: color,
          semanticsLabel: semantics,
          footer: delta == null
              ? null
              : VariationText(
                  delta: delta,
                  unit: '',
                  decimals: decimals,
                  suffix: ' vs mês anterior',
                ),
        ),
      );
    }

    final cards = [
      card(
        'Volume (reps)',
        fmtNum(m.reps, decimals: 0),
        '',
        m.prevReps,
        m.reps,
        'Volume do mês, ${fmtNum(m.reps, decimals: 0)} repetições; mês anterior ${fmtNum(m.prevReps, decimals: 0)}',
      ),
      card(
        'Isometria',
        fmtNum(m.secs, decimals: 0),
        's',
        m.prevSecs,
        m.secs,
        'Tempo de isometria no mês, ${fmtNum(m.secs, decimals: 0)} segundos; mês anterior ${fmtNum(m.prevSecs, decimals: 0)}',
      ),
      if (m.tons > 0 || m.prevTons > 0)
        card(
          'Tonelagem',
          fmtNum(m.tons / 1000, decimals: 1),
          't',
          m.prevTons / 1000,
          m.tons / 1000,
          'Tonelagem do mês, ${fmtNum(m.tons / 1000, decimals: 1)} toneladas levantadas; mês anterior ${fmtNum(m.prevTons / 1000, decimals: 1)}',
          decimals: 1,
        ),
      card(
        'Recordes do mês',
        '${m.records}',
        '',
        null,
        0,
        'Recordes do mês, ${m.records}',
      ),
      card(
        'Sequência',
        '$streak',
        streak == 1 ? 'dia' : 'dias',
        null,
        0,
        'Sequência atual, $streak dias',
        color: FolegoColors.ember,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final x in cards) SizedBox(width: w, child: x)],
        );
      },
    );
  }
}

class _RecordsTimeline extends ConsumerWidget {
  const _RecordsTimeline();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(recordsProvider).value;
    if (list == null) return const LoadingView();
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.emoji_events_outlined,
        message:
            'Nenhum recorde ainda. Supere um lançamento anterior e ele '
            'aparece aqui.',
      );
    }
    // Ganho de cada recorde contra o recorde anterior do mesmo exercício.
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final r = list[i];
          final older = list
              .skip(i + 1)
              .where(
                (x) => x.exercise.id == r.exercise.id && x.isLoad == r.isLoad,
              )
              .firstOrNull;
          final gain = older == null
              ? null
              : r.record.value - older.record.value;
          final value = r.isLoad
              ? '${fmtNum(r.record.value)} kg'
              : fmtExercise(r.record.value, r.exercise.unit);
          final gainUnit = r.isLoad ? 'kg' : r.exercise.unit.short;
          return Semantics(
            label:
                'Recorde de ${r.exercise.name}: $value em ${fmtDate(r.record.date)}',
            excludeSemantics: true,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ExerciseImage(r.exercise, size: 44),
              title: Text(r.exercise.name),
              subtitle: Text(fmtDate(r.record.date)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    style: numberStyle(18, color: FolegoColors.ember),
                  ),
                  if (gain != null)
                    Text(
                      '+${fmtNum(gain, decimals: r.isLoad ? 1 : 0)} $gainUnit',
                      style: const TextStyle(
                        fontSize: 12,
                        color: FolegoColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
