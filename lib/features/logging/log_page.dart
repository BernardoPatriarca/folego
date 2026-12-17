// Aba Lançar: força (exercício + realizado + esforço) ou cardio, numa tela só.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/models.dart';
import '../../domain/numbers.dart';
import '../cardio/cardio_form.dart';
import '../plan/exercise_image.dart';
import 'log_request.dart';

class LogPage extends ConsumerStatefulWidget {
  const LogPage({super.key});

  @override
  ConsumerState<LogPage> createState() => _LogPageState();
}

class _LogPageState extends ConsumerState<LogPage> {
  final _value = TextEditingController();
  final _cardioKey = GlobalKey<CardioFormState>();
  late DateTime _date;
  bool _cardio = false;
  int? _exerciseId;
  int? _effort;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final r = ref.read(logRequestProvider);
      if (r != null) _apply(r);
    });
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _apply(LogRequest r) {
    ref.read(logRequestProvider.notifier).consume();
    setState(() {
      _date = r.date;
      _cardio = r.cardio;
    });
    _cardioKey.currentState?.setDate(r.date);
    if (r.exerciseId != null) _select(r.exerciseId!);
  }

  /// Escolhe o exercício e pré-preenche com o que já existe no dia.
  Future<void> _select(int exerciseId) async {
    setState(() {
      _exerciseId = exerciseId;
      _error = null;
    });
    final goals = await ref.read(goalsForDateProvider(_date).future);
    if (!mounted || _exerciseId != exerciseId) return;
    final g = goals.where((g) => g.exercise.id == exerciseId).firstOrNull;
    setState(() {
      _value.text = g?.goal.done != null ? numToField(g!.goal.done) : '';
      _effort = g?.goal.effort;
    });
  }

  Future<void> _changeDate(DateTime d) async {
    setState(() => _date = d);
    _cardioKey.currentState?.setDate(d);
    if (_exerciseId != null) await _select(_exerciseId!);
  }

  void _step(int delta, ExerciseUnit unit) {
    final step = unit == ExerciseUnit.seconds ? 5 : 1;
    final current = parseDecimal(_value.text) ?? 0;
    final next = (current + delta * step).clamp(0, 100000);
    HapticFeedback.selectionClick();
    setState(() {
      _value.text = numToField(next);
      _error = null;
    });
  }

  Future<void> _save(Exercise exercise) async {
    final v = parseDecimal(_value.text);
    if (v == null) {
      setState(() => _error = 'Digite quanto você fez');
      return;
    }
    if (v < 0) {
      setState(() => _error = 'Não pode ser negativo');
      return;
    }
    if (v != v.roundToDouble()) {
      setState(() => _error = 'Use um número inteiro');
      return;
    }
    setState(() => _saving = true);
    final r = await ref
        .read(workoutRepositoryProvider)
        .logDone(
          date: _date,
          exerciseId: exercise.id!,
          done: v,
          effort: _effort,
        );
    ref.bumpData();
    if (!mounted) return;
    setState(() => _saving = false);
    if (r.isRecord) {
      showMessage(
        context,
        'Novo recorde: ${exercise.name.toLowerCase()} ${fmtExercise(v, exercise.unit).replaceAll(' s', 's')}',
        icon: Icons.emoji_events,
      );
    } else {
      showMessage(
        context,
        '${exercise.name}: ${fmtExercise(v, exercise.unit)} lançado '
        'em ${fmtDateShort(_date)}.',
        icon: Icons.check_circle,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(logRequestProvider, (_, next) {
      if (next != null) _apply(next);
    });
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: screenAppBar(
        title: 'Lançar',
        actions: [
          // Chip do dia: abre o seletor de data (mesmo limite de antes).
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: TextButton(
              key: const Key('dia-lancamento'),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(1900),
                  lastDate: today,
                );
                if (picked != null) _changeDate(picked);
              },
              style: TextButton.styleFrom(
                backgroundColor: FolegoColors.surfaceHigh,
                foregroundColor: FolegoColors.textSecondary,
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                tapTargetSize: MaterialTapTargetSize.padded,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontFamily: bodyFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(
                _date == today ? 'Hoje' : fmtDateShort(_date),
                semanticsLabel: 'Dia do lançamento: ${fmtDate(_date)}',
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Força')),
                ButtonSegment(value: true, label: Text('Cardio')),
              ],
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              selected: {_cardio},
              onSelectionChanged: (s) => setState(() => _cardio = s.first),
            ),
            const SizedBox(height: 12),
            if (_cardio)
              CardioForm(key: _cardioKey, initialDate: _date, showDate: false)
            else
              _strength(context),
          ],
        ),
      ),
    );
  }

  Widget _strength(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final exercises = ref.watch(activeExercisesProvider).value ?? const [];
    final goals = ref.watch(goalsForDateProvider(_date)).value ?? const [];
    final goalByExercise = {for (final g in goals) g.exercise.id: g};
    // Planejados do dia primeiro.
    final ordered = [
      ...exercises.where((e) => goalByExercise.containsKey(e.id)),
      ...exercises.where((e) => !goalByExercise.containsKey(e.id)),
    ];
    final selected = ordered.where((e) => e.id == _exerciseId).firstOrNull;
    final goal = selected == null ? null : goalByExercise[selected.id];

    if (exercises.isEmpty) {
      return const EmptyState(
        icon: Icons.fitness_center,
        message: 'Nenhum exercício ativo. Ative em Mais › Exercícios.',
      );
    }

    final isToday = _date == ref.read(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Exercício', style: t.bodySmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in ordered)
                    ChoiceChip(
                      label: Text(
                        goalByExercise[e.id] == null
                            ? e.name
                            : '${e.name} · meta ${fmtNum(goalByExercise[e.id]!.goal.target, decimals: 0)}',
                      ),
                      avatar: goalByExercise[e.id]?.goal.isLogged == true
                          ? const Icon(Icons.check, size: 16)
                          : null,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      selected: e.id == _exerciseId,
                      onSelected: (_) => _select(e.id!),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (selected == null)
          const AppCard(
            child: EmptyState(
              icon: Icons.touch_app_outlined,
              message: 'Escolha o exercício para lançar o que você fez.',
            ),
          )
        else ...[
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: ExerciseImage(selected, size: 100)),
                const SizedBox(height: 12),
                Text(
                  selected.name,
                  textAlign: TextAlign.center,
                  style: t.headlineSmall?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 2),
                Text(
                  goal == null
                      ? 'Sem meta planejada neste dia'
                      : 'Feito ${isToday ? 'hoje' : 'no dia'}: '
                            '${fmtNum(goal.goal.done ?? 0, decimals: 0)} de '
                            '${fmtExercise(goal.goal.target, selected.unit)}'
                            '${goal.goal.bold ? ' (ousada)' : ''}',
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _RoundButton(
                      icon: Icons.remove,
                      label: 'Diminuir',
                      onPressed: () => _step(-1, selected.unit),
                    ),
                    Expanded(
                      // Número e unidade juntos e centralizados ("15 reps").
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 36),
                              child: IntrinsicWidth(
                                child: TextField(
                                  key: const Key('valor-realizado'),
                                  controller: _value,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: numberStyle(54),
                                  onChanged: (_) =>
                                      setState(() => _error = null),
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: numberStyle(
                                      54,
                                      color: FolegoColors.borderStrong,
                                    ),
                                    filled: false,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          ExcludeSemantics(
                            child: Text(
                              selected.unit.short,
                              style: numberStyle(
                                18,
                                color: FolegoColors.textSecondary,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _RoundButton(
                      icon: Icons.add,
                      label: 'Aumentar',
                      onPressed: () => _step(1, selected.unit),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 4),
                  Center(child: WarningLine(_error!)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Esforço percebido',
                        style: t.titleSmall?.copyWith(fontSize: 15),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        _effort == null
                            ? 'Opcional · 1 leve, 10 máximo'
                            : _effortLabel(_effort!),
                        textAlign: TextAlign.end,
                        style: t.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _EffortPicker(
                  value: _effort,
                  labelOf: _effortLabel,
                  onChanged: (v) => setState(() => _effort = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('salvar-lancamento'),
            onPressed: _saving ? null : () => _save(selected),
            child: const Text('Salvar lançamento'),
          ),
        ],
      ],
    );
  }

  String _effortLabel(int e) => switch (e) {
    <= 2 => '$e · muito leve',
    <= 4 => '$e · leve',
    <= 6 => '$e · moderado',
    <= 8 => '$e · pesado',
    _ => '$e · máximo',
  };
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: label,
      iconSize: 26,
      style: IconButton.styleFrom(
        minimumSize: const Size(52, 52),
        fixedSize: const Size(52, 52),
        backgroundColor: FolegoColors.surfaceHigh,
        foregroundColor: FolegoColors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}

/// Esforço percebido 1–10 em botões iguais; o escolhido fica em brasa.
/// Tocar de novo no escolhido limpa (é opcional).
class _EffortPicker extends StatelessWidget {
  const _EffortPicker({
    required this.value,
    required this.labelOf,
    required this.onChanged,
  });

  final int? value;
  final String Function(int) labelOf;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Uma linha de 10; em telas muito estreitas, duas de 5.
        final perRow = c.maxWidth / 10 >= 28 ? 10 : 5;
        const gap = 5.0;
        final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 1; i <= 10; i++)
              Semantics(
                button: true,
                selected: value == i,
                label: 'Esforço ${labelOf(i)}',
                excludeSemantics: true,
                child: Tooltip(
                  message: labelOf(i),
                  child: Material(
                    key: Key('esforco-$i'),
                    color: value == i
                        ? FolegoColors.ember
                        : FolegoColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(9),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => onChanged(value == i ? null : i),
                      child: SizedBox(
                        width: w,
                        height: 40,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$i',
                              style: TextStyle(
                                fontFamily: bodyFont,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                fontFeatures: tabular,
                                color: value == i
                                    ? FolegoColors.onAccent
                                    : FolegoColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
