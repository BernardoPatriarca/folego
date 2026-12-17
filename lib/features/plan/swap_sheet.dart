// "Trocar treino de hoje": faz numa data o treino de outro dia da semana,
// sem mexer na ficha. Opcionalmente faz a troca inversa no outro dia da
// mesma semana (ex.: hoje o de quarta, e na quarta o de segunda).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';

String _lower(String s) => s.toLowerCase();

/// Data da mesma semana (segunda a domingo) de [date] que cai em [weekday].
DateTime sameWeekDay(DateTime date, int weekday) =>
    addDays(dateOnly(date), weekday - date.weekday);

Future<void> showSwapSheet(BuildContext context, DateTime date) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SwapSheet(date: dateOnly(date)),
    );

class _SwapSheet extends ConsumerStatefulWidget {
  const _SwapSheet({required this.date});
  final DateTime date;

  @override
  ConsumerState<_SwapSheet> createState() => _SwapSheetState();
}

class _SwapSheetState extends ConsumerState<_SwapSheet> {
  int? _picked;
  bool _reverse = true;

  DateTime get date => widget.date;

  /// Outro dia da troca inversa: na mesma semana e ainda por vir.
  DateTime? _reverseDate(int weekday) {
    final d = sameWeekDay(date, weekday);
    return d.isAfter(date) ? d : null;
  }

  Future<void> _apply(List<WorkoutPlan> plans, int currentDay) async {
    final repo = ref.read(planRepositoryProvider);
    final picked = _picked!;
    await repo.setSwap(date, picked);
    if (picked == date.weekday) {
      // Desfazendo: desfaz também a troca inversa que ainda está por vir.
      final back = _reverseDate(currentDay);
      if (back != null && await repo.swapFor(back) == date.weekday) {
        await repo.setSwap(back, null);
      }
    } else {
      final other = _reverseDate(picked);
      if (_reverse && other != null) await repo.setSwap(other, date.weekday);
    }
    ref.bumpData();
    if (!mounted) return;
    final nav = Navigator.of(context);
    final name = plans.firstWhere((p) => p.weekday == picked).name;
    showMessage(
      context,
      picked == date.weekday
          ? 'Voltou ao treino normal do dia.'
          : 'Hoje: $name.',
      icon: Icons.swap_horiz,
    );
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(plansProvider).value ?? const <WorkoutPlan>[];
    final current = ref.watch(planForDateProvider(date)).value;
    final currentDay = current?.weekday ?? date.weekday;
    final picked = _picked ?? currentDay;
    final t = Theme.of(context).textTheme;
    final own = weekdayNames[date.weekday - 1];
    final other = picked == date.weekday ? null : _reverseDate(picked);
    final otherHasSwap = other == null
        ? null
        : ref.watch(_swapProvider(other)).value;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Trocar treino', style: t.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${capitalize(fmtDateLong(date))}: escolha o treino que vai '
              'fazer. Vale só para este dia; a ficha não muda.',
              style: t.bodySmall,
            ),
            const SizedBox(height: 8),
            Flexible(
              child: RadioGroup<int>(
                groupValue: picked,
                onChanged: (v) => setState(() => _picked = v),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in plans)
                      RadioListTile<int>(
                        key: ValueKey('troca-${p.weekday}'),
                        value: p.weekday,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          '${weekdayNames[p.weekday - 1]} · ${p.name}',
                        ),
                        subtitle: p.weekday == date.weekday
                            ? const Text('treino normal do dia')
                            : null,
                      ),
                  ],
                ),
              ),
            ),
            if (other != null)
              CheckboxListTile(
                key: const Key('troca-inversa'),
                value: _reverse,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (v) => setState(() => _reverse = v ?? false),
                title: Text(
                  'E fazer o treino de ${_lower(own)} na '
                  '${_lower(weekdayNames[picked - 1])} (${fmtDateShort(other)})',
                ),
                subtitle: otherHasSwap != null
                    ? const Text(
                        'Substitui a troca já marcada nesse dia.',
                        style: TextStyle(color: FolegoColors.warning),
                      )
                    : null,
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.swap_horiz),
              label: Text(picked == currentDay ? 'Manter' : 'Trocar'),
              onPressed: picked == currentDay
                  ? () => Navigator.of(context).pop()
                  : () => _apply(plans, currentDay),
            ),
          ],
        ),
      ),
    );
  }
}

final _swapProvider = FutureProvider.family<int?, DateTime>((ref, date) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).swapFor(date);
});

/// "Trocado: treino de quarta" (ou nada, se não houve troca).
String? swapLabel(WorkoutPlan? plan, DateTime date) =>
    plan == null || plan.weekday == date.weekday
    ? null
    : 'Trocado: treino de ${_lower(plan.weekdayName)} em vez do de '
          '${_lower(weekdayNames[date.weekday - 1])}';
