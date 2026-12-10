// Conversão entre linhas do SQLite e modelos de domínio.
import '../../domain/body_metrics.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';

bool _b(Object? v) => v == 1 || v == true;
double? _d(Object? v) => v == null ? null : (v as num).toDouble();
int? _i(Object? v) => v == null ? null : (v as num).toInt();

Exercise exerciseFromRow(Map<String, Object?> r) => Exercise(
      id: r['id'] as int,
      name: r['nome'] as String,
      unit: ExerciseUnit.fromDb(r['unidade'] as String),
      group: r['grupo'] as String?,
      active: _b(r['ativo']),
      order: _i(r['ordem']) ?? 0,
      image: r['imagem'] as String?,
    );

Map<String, Object?> exerciseToRow(Exercise e) => {
      'nome': e.name.trim(),
      'unidade': e.unit.db,
      'grupo': e.group,
      'ativo': e.active ? 1 : 0,
      'ordem': e.order,
    };

WorkoutDay dayFromRow(Map<String, Object?> r) => WorkoutDay(
      id: r['id'] as int,
      date: fromIsoDate(r['data'] as String),
      rest: _b(r['descanso']),
      note: r['observacao'] as String?,
    );

Goal goalFromRow(Map<String, Object?> r) => Goal(
      id: r['id'] as int,
      dayId: r['treino_dia_id'] as int,
      exerciseId: r['exercicio_id'] as int,
      target: _d(r['alvo'])!,
      sets: _i(r['series']),
      done: _d(r['realizado']),
      effort: _i(r['esforco']),
      bold: _b(r['ousada']),
    );

CardioSession cardioFromRow(Map<String, Object?> r) => CardioSession(
      id: r['id'] as int,
      dayId: r['treino_dia_id'] as int,
      type: r['tipo'] as String,
      durationMin: _d(r['duracao_min'])!,
      kcal: _d(r['kcal']),
      avgHr: _i(r['fc_media']),
      maxHr: _i(r['fc_max']),
      distanceKm: _d(r['distancia_km']),
      steps: _i(r['passos']),
      note: r['observacao'] as String?,
    );

Map<String, Object?> cardioToRow(CardioSession c) => {
      'treino_dia_id': c.dayId,
      'tipo': c.type,
      'duracao_min': c.durationMin,
      'kcal': c.kcal,
      'fc_media': c.avgHr,
      'fc_max': c.maxHr,
      'distancia_km': c.distanceKm,
      'passos': c.steps,
      'observacao': c.note,
    };

MeasureType measureTypeFromRow(Map<String, Object?> r) => MeasureType(
      id: r['id'] as int,
      name: r['nome'] as String,
      unit: r['unidade'] as String,
      category: MeasureCategory.fromDb(r['categoria'] as String),
      active: _b(r['ativo']),
      order: _i(r['ordem']) ?? 0,
    );

Map<String, Object?> measureTypeToRow(MeasureType t) => {
      'nome': t.name.trim(),
      'unidade': t.unit.trim(),
      'categoria': t.category.db,
      'ativo': t.active ? 1 : 0,
      'ordem': t.order,
    };

BodyAssessment assessmentFromRow(
    Map<String, Object?> r, Map<int, double> measures) {
  final values = <String, double>{};
  for (final m in bodyMetrics) {
    final v = _d(r[m.key]);
    if (v != null) values[m.key] = v;
  }
  return BodyAssessment(
    id: r['id'] as int,
    date: fromIsoDate(r['data'] as String),
    origin: r['origem'] as String?,
    values: values,
    measures: measures,
    note: r['observacao'] as String?,
  );
}

Map<String, Object?> assessmentToRow(BodyAssessment a) => {
      'data': toIsoDate(a.date),
      'origem': (a.origin?.trim().isEmpty ?? true) ? null : a.origin!.trim(),
      for (final m in bodyMetrics)
        m.key: m.isInt ? a[m.key]?.round() : a[m.key],
      'observacao': (a.note?.trim().isEmpty ?? true) ? null : a.note!.trim(),
    };

BodyGoal bodyGoalFromRow(Map<String, Object?> r) => BodyGoal(
      id: r['id'] as int,
      metric: r['metrica'] as String,
      target: _d(r['valor_alvo'])!,
      targetDate: r['data_alvo'] == null
          ? null
          : fromIsoDate(r['data_alvo'] as String),
      active: _b(r['ativa']),
    );

Map<String, Object?> bodyGoalToRow(BodyGoal g) => {
      'metrica': g.metric,
      'valor_alvo': g.target,
      'data_alvo': g.targetDate == null ? null : toIsoDate(g.targetDate!),
      'ativa': g.active ? 1 : 0,
    };

WorkoutPlan planFromRow(Map<String, Object?> r, List<PlanItem> items) =>
    WorkoutPlan(
      id: r['id'] as int,
      weekday: r['dia_semana'] as int,
      name: r['nome'] as String,
      type: PlanType.fromDb(r['tipo'] as String),
      cardioMinMin: _i(r['cardio_min_min']),
      cardioMinMax: _i(r['cardio_min_max']),
      note: r['observacao'] as String?,
      items: items,
    );

PlanItem planItemFromRow(
        Map<String, Object?> r, Exercise exercise, List<Exercise> subs) =>
    PlanItem(
      id: r['id'] as int,
      planId: r['ficha_treino_id'] as int,
      exercise: exercise,
      order: _i(r['ordem']) ?? 0,
      sets: _i(r['series']) ?? 3,
      repsMin: _i(r['reps_min']),
      repsMax: _i(r['reps_max']),
      perSide: _b(r['por_lado']),
      restSec: _i(r['descanso_seg']),
      incrementKg: _d(r['incremento_kg']) ?? 2.5,
      note: r['observacao'] as String?,
      substitutes: subs,
    );

Map<String, Object?> planItemToRow(PlanItem i) => {
      'series': i.sets,
      'reps_min': i.repsMin,
      'reps_max': i.repsMax,
      'por_lado': i.perSide ? 1 : 0,
      'descanso_seg': i.restSec,
      'incremento_kg': i.incrementKg,
      'observacao': (i.note?.trim().isEmpty ?? true) ? null : i.note!.trim(),
    };

SetLog setFromRow(Map<String, Object?> r) => SetLog(
      id: r['id'] as int,
      dayId: r['treino_dia_id'] as int,
      planItemId: _i(r['ficha_exercicio_id']),
      exerciseId: r['exercicio_id'] as int,
      number: r['numero'] as int,
      loadKg: _d(r['carga_kg']),
      reps: _d(r['reps'])!,
    );
