// Editor da ficha semanal: treino de cada dia, exercícios (adicionar,
// remover, reordenar), séries/reps/descanso e substitutos.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../domain/models.dart';
import '../../domain/numbers.dart';
import '../catalog/catalog_pages.dart' show exerciseGroups;
import '../catalog/catalog_repository.dart';
import 'exercise_image.dart';

class PlanEditorPage extends ConsumerWidget {
  const PlanEditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider).value;
    final today = ref.watch(todayProvider);
    return DefaultTabController(
      length: 7,
      initialIndex: today.weekday - 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FICHA DE TREINO'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final d in weekdayNames) Tab(text: d.substring(0, 3)),
            ],
          ),
        ),
        body: plans == null
            ? const LoadingView()
            : TabBarView(
                children: [
                  for (var wd = 1; wd <= 7; wd++)
                    _DayEditor(
                      weekday: wd,
                      plan: plans.where((p) => p.weekday == wd).firstOrNull,
                    ),
                ],
              ),
      ),
    );
  }
}

class _DayEditor extends ConsumerWidget {
  const _DayEditor({required this.weekday, required this.plan});
  final int weekday;
  final WorkoutPlan? plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final p = plan;
    if (p == null) {
      return EmptyState(
        icon: Icons.event_note_outlined,
        message: 'Sem treino na ${weekdayNames[weekday - 1].toLowerCase()}.',
        actionLabel: 'Criar treino',
        onAction: () => _editHeader(context, ref,
            WorkoutPlan(weekday: weekday, name: 'Treino', type: PlanType.strength)),
      );
    }
    final repo = ref.read(planRepositoryProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        AppCard(
          onTap: () => _editHeader(context, ref, p),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: t.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      [
                        p.type.label,
                        if (p.type == PlanType.cardioCore && p.cardioLabel != null)
                          'cardio ${p.cardioLabel}',
                        '${p.items.length} exercícios',
                      ].join(' · '),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, color: FolegoColors.textSecondary),
            ],
          ),
        ),
        if (p.type != PlanType.rest) ...[
          const SectionTitle('Exercícios'),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text('Toque para editar; segure e arraste para reordenar.',
                style: t.bodySmall),
          ),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) async {
              final ids = [for (final i in p.items) i.id!];
              ids.insert(to, ids.removeAt(from));
              await repo.reorderItems(ids);
              ref.bumpData();
            },
            children: [
              for (final (idx, item) in p.items.indexed)
                ReorderableDelayedDragStartListener(
                  key: ValueKey(item.id),
                  index: idx,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.all(10),
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => _ItemEditor(itemId: item.id!),
                      ),
                      child: Row(
                        children: [
                          ExerciseImage(item.exercise, size: 48),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.exercise.name, style: t.titleSmall),
                                Text(
                                  [
                                    item.prescription,
                                    if (item.substitutes.isNotEmpty)
                                      '${item.substitutes.length} substitutos',
                                  ].join(' · '),
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          ReorderableDragStartListener(
                            index: idx,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.drag_handle,
                                  semanticLabel: 'Arrastar para reordenar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Adicionar exercício'),
            onPressed: () async {
              final e = await pickExercise(context,
                  exclude: {for (final i in p.items) i.exercise.id!});
              if (e == null) return;
              await repo.addItem(p.id!, e.id!);
              ref.bumpData();
            },
          ),
        ],
      ],
    );
  }

  Future<void> _editHeader(
      BuildContext context, WidgetRef ref, WorkoutPlan p) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _HeaderForm(plan: p),
    );
  }
}

class _HeaderForm extends ConsumerStatefulWidget {
  const _HeaderForm({required this.plan});
  final WorkoutPlan plan;

  @override
  ConsumerState<_HeaderForm> createState() => _HeaderFormState();
}

class _HeaderFormState extends ConsumerState<_HeaderForm> {
  late final _name = TextEditingController(text: widget.plan.name);
  late final _min =
      TextEditingController(text: numToField(widget.plan.cardioMinMin));
  late final _max =
      TextEditingController(text: numToField(widget.plan.cardioMinMax));
  late PlanType _type = widget.plan.type;

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final cardio = _type == PlanType.cardioCore;
    await ref.read(planRepositoryProvider).savePlan(WorkoutPlan(
          id: widget.plan.id,
          weekday: widget.plan.weekday,
          name: _name.text,
          type: _type,
          cardioMinMin: cardio ? parseDecimal(_min.text)?.round() : null,
          cardioMinMax: cardio ? parseDecimal(_max.text)?.round() : null,
          note: widget.plan.note,
        ));
    ref.bumpData();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(weekdayNames[widget.plan.weekday - 1].toUpperCase(),
                style: t.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nome do treino'),
            ),
            const SizedBox(height: 16),
            SegmentedButton<PlanType>(
              segments: [
                for (final pt in PlanType.values)
                  ButtonSegment(value: pt, label: Text(pt.label)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            if (_type == PlanType.cardioCore) ...[
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: NumberField(
                        controller: _min,
                        label: 'Cardio mín.',
                        suffix: 'min',
                        decimal: false)),
                const SizedBox(width: 12),
                Expanded(
                    child: NumberField(
                        controller: _max,
                        label: 'Cardio máx.',
                        suffix: 'min',
                        decimal: false)),
              ]),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}

/// Editor de um exercício da ficha (lê a versão atual do banco a cada
/// mudança, para refletir substitutos adicionados/removidos).
class _ItemEditor extends ConsumerStatefulWidget {
  const _ItemEditor({required this.itemId});
  final int itemId;

  @override
  ConsumerState<_ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends ConsumerState<_ItemEditor> {
  final _sets = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _rest = TextEditingController();
  final _inc = TextEditingController();
  final _note = TextEditingController();
  bool _toFailure = false;
  bool _perSide = false;
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_sets, _min, _max, _rest, _inc, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(PlanItem i) {
    _loaded = true;
    _sets.text = '${i.sets}';
    _min.text = numToField(i.repsMin);
    _max.text = numToField(i.repsMax);
    _rest.text = numToField(i.restSec);
    _inc.text = numToField(i.incrementKg);
    _note.text = i.note ?? '';
    _toFailure = i.repsMin == null && i.repsMax == null;
    _perSide = i.perSide;
  }

  Future<void> _save(PlanItem i) async {
    final sets = parseDecimal(_sets.text)?.round();
    if (sets == null || sets < 1 || sets > 20) {
      showMessage(context, 'Séries: de 1 a 20.');
      return;
    }
    var min = _toFailure ? null : parseDecimal(_min.text)?.round();
    var max = _toFailure ? null : parseDecimal(_max.text)?.round();
    if (min != null && max != null && min > max) (min, max) = (max, min);
    await ref.read(planRepositoryProvider).updateItem(PlanItem(
          id: i.id,
          planId: i.planId,
          exercise: i.exercise,
          sets: sets,
          repsMin: min,
          repsMax: max ?? min,
          perSide: _perSide,
          restSec: parseDecimal(_rest.text)?.round(),
          incrementKg: parseDecimal(_inc.text) ?? 2.5,
          note: _note.text,
        ));
    ref.bumpData();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(plansProvider).value ?? const <WorkoutPlan>[];
    final item = plans
        .expand((p) => p.items)
        .where((i) => i.id == widget.itemId)
        .firstOrNull;
    if (item == null) return const SizedBox(height: 200, child: LoadingView());
    if (!_loaded) _load(item);
    final t = Theme.of(context).textTheme;
    final repo = ref.read(planRepositoryProvider);
    final secs = item.exercise.unit == ExerciseUnit.seconds;

    return Padding(
      padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              ExerciseImage(item.exercise, size: 56),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(item.exercise.name.toUpperCase(),
                      style: t.titleLarge)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: NumberField(
                      controller: _sets, label: 'Séries', decimal: false)),
              const SizedBox(width: 12),
              Expanded(
                  child: NumberField(
                      controller: _rest,
                      label: 'Descanso',
                      suffix: 's',
                      decimal: false)),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Perto da falha (sem faixa de reps)'),
              value: _toFailure,
              onChanged: (v) => setState(() => _toFailure = v),
            ),
            if (!_toFailure)
              Row(children: [
                Expanded(
                    child: NumberField(
                        controller: _min,
                        label: secs ? 'Tempo mín.' : 'Reps mín.',
                        suffix: secs ? 's' : null,
                        decimal: false)),
                const SizedBox(width: 12),
                Expanded(
                    child: NumberField(
                        controller: _max,
                        label: secs ? 'Tempo máx.' : 'Reps máx.',
                        suffix: secs ? 's' : null,
                        decimal: false)),
              ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Por lado (cada perna/braço)'),
              value: _perSide,
              onChanged: (v) => setState(() => _perSide = v),
            ),
            NumberField(
              controller: _inc,
              label: 'Aumento de carga sugerido',
              suffix: 'kg',
              helper: 'Sugerido ao bater as reps máx. em tudo.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Observação'),
            ),
            const SectionTitle('Substitutos'),
            Text('Em ordem de preferência.', style: t.bodySmall),
            const SizedBox(height: 4),
            if (item.substitutes.isEmpty)
              Text('Nenhum substituto.', style: t.bodySmall)
            else
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) async {
                  final ids = [for (final e in item.substitutes) e.id!];
                      ids.insert(to, ids.removeAt(from));
                  await repo.reorderSubstitutes(item.id!, ids);
                  ref.bumpData();
                },
                children: [
                  for (final (idx, e) in item.substitutes.indexed)
                    ListTile(
                      key: ValueKey(e.id),
                      contentPadding: EdgeInsets.zero,
                      leading: ExerciseImage(e, size: 40),
                      title: Text(e.name),
                      subtitle: Text('${idx + 1}ª opção'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PopupMenuButton<String>(
                            tooltip: 'Opções de ${e.name}',
                            onSelected: (v) async {
                              if (v == 'main') {
                                await repo.promoteSubstitute(item.id!, e.id!);
                              } else {
                                await repo.removeSubstitute(item.id!, e.id!);
                              }
                              ref.bumpData();
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                  value: 'main',
                                  child: Text('Tornar principal')),
                              PopupMenuItem(
                                  value: 'remove', child: Text('Remover')),
                            ],
                          ),
                          ReorderableDragStartListener(
                            index: idx,
                            child: const Icon(Icons.drag_handle,
                                semanticLabel: 'Arrastar para reordenar'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Adicionar substituto'),
              onPressed: () async {
                final e = await pickExercise(context,
                    exclude: {for (final x in item.options) x.id!});
                if (e == null) return;
                await repo.addSubstitute(item.id!, e.id!);
                ref.bumpData();
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
                onPressed: () => _save(item), child: const Text('Salvar')),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: FolegoColors.bold),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remover da ficha'),
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: 'Remover ${item.exercise.name}?',
                    message: 'Sai da ficha com os substitutos. As séries já '
                        'registradas continuam no histórico.',
                    confirmLabel: 'Remover');
                if (!ok) return;
                await repo.deleteItem(item.id!);
                ref.bumpData();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Escolhe um exercício do catálogo (com busca) ou cria um novo.
Future<Exercise?> pickExercise(BuildContext context, {Set<int> exclude = const {}}) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ExercisePicker(exclude: exclude),
  );
}

class _ExercisePicker extends ConsumerStatefulWidget {
  const _ExercisePicker({required this.exclude});
  final Set<int> exclude;

  @override
  ConsumerState<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends ConsumerState<_ExercisePicker> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[áàâã]'), 'a')
      .replaceAll(RegExp('[éê]'), 'e')
      .replaceAll('í', 'i')
      .replaceAll(RegExp('[óôõ]'), 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ç', 'c');

  Future<void> _create(String name) async {
    String? group;
    var unit = ExerciseUnit.reps;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Novo: $name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<ExerciseUnit>(
                segments: const [
                  ButtonSegment(value: ExerciseUnit.reps, label: Text('Reps')),
                  ButtonSegment(
                      value: ExerciseUnit.seconds, label: Text('Segundos')),
                ],
                selected: {unit},
                onSelectionChanged: (s) => setLocal(() => unit = s.first),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final g in exerciseGroups)
                  ChoiceChip(
                    label: Text(g),
                    selected: group == g,
                    onSelected: (_) => setLocal(() => group = g),
                  ),
              ]),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Criar')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final repo = ref.read(catalogRepositoryProvider);
    try {
      final id = await repo.addExercise(
          Exercise(name: name, unit: unit, group: group, active: false));
      ref.bumpData();
      final e = await repo.exercise(id);
      if (mounted) Navigator.pop(context, e);
    } on CatalogException catch (err) {
      if (mounted) showMessage(context, err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(exercisesProvider).value ?? const <Exercise>[];
    final q = _norm(_query.text.trim());
    final list = [
      for (final e in all)
        if (!widget.exclude.contains(e.id) && (q.isEmpty || _norm(e.name).contains(q)))
          e
    ]..sort((a, b) => _norm(a.name).compareTo(_norm(b.name)));
    final exact = all.any((e) => _norm(e.name) == q);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _query,
                autofocus: true,
                decoration: const InputDecoration(
                    labelText: 'Buscar exercício',
                    prefixIcon: Icon(Icons.search)),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (q.isNotEmpty && !exact)
              ListTile(
                leading: const Icon(Icons.add_circle_outline,
                    color: FolegoColors.lime),
                title: Text('Criar "${_query.text.trim()}"'),
                onTap: () => _create(_query.text.trim()),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final e = list[i];
                  return ListTile(
                    leading: ExerciseImage(e, size: 40),
                    title: Text(e.name),
                    subtitle: e.group == null ? null : Text(e.group!),
                    onTap: () => Navigator.pop(context, e),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
