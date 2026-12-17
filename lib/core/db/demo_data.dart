// Histórico fictício para capturas de tela e demonstração.
//
// Só entra no app com `--dart-define=FOLEGO_DEMO=true` num build que não seja
// de release (ver main.dart e docs/screenshots/capture.sh). Sem a flag, o
// compilador descarta este código. Grava em cima dos dados de exemplo da
// instalação nova (perfil, avaliação e ficha da pessoa fictícia).
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../../domain/models.dart';
import '../../features/body/body_repository.dart';
import '../../features/cardio/cardio_repository.dart';
import '../../features/plan/plan_repository.dart';
import '../../features/today/workout_repository.dart';

const demoBuild = bool.fromEnvironment('FOLEGO_DEMO');

const _flagKey = 'demo_carregado';

/// Carga inicial (kg) de cada exercício da ficha de exemplo.
const _baseLoad = <String, double>{
  'Agachamento goblet': 14,
  'Supino com halteres': 10,
  'Remada unilateral com halter': 12,
  'Elevação lateral': 4,
  'Levantamento terra romeno': 30,
  'Desenvolvimento com halteres': 7,
  'Puxada na frente': 30,
  'Afundo andando': 6,
  'Rosca martelo': 7,
  'Hip thrust': 40,
  'Supino inclinado na máquina': 15,
  'Remada baixa no triângulo': 25,
  'Cadeira flexora': 20,
  'Tríceps corda': 12.5,
};

/// Grava ~8 semanas de treinos, cardio, metas do dia e avaliações até
/// [now]. Roda uma vez só (marca em `config`).
Future<void> loadDemoData(Database db, DateTime now) async {
  final done = await db.query('config', where: 'chave = ?', whereArgs: [_flagKey]);
  if (done.isNotEmpty) return;

  final today = DateTime(now.year, now.month, now.day);
  final w = WorkoutRepository(db);
  final plan = PlanRepository(db, w);
  final cardio = CardioRepository(db, w);
  final body = BodyRepository(db);
  final plans = await plan.plans();
  if (plans.length != 7) return;

  final ex = {
    for (final r in await db.query('exercicio')) r['nome'] as String: r['id'] as int
  };
  final rnd = Random(42);
  const weeks = 8;
  final start = today.subtract(const Duration(days: weeks * 7));

  for (var d = start; d.isBefore(today); d = d.add(const Duration(days: 1))) {
    final week = d.difference(start).inDays ~/ 7;
    final p = plans[d.weekday - 1];
    // faltas só no começo, para a sequência atual ficar de ~4 semanas
    final skip = rnd.nextDouble() < 0.12 && week < 4;
    if (p.type == PlanType.strength && !skip) {
      await _strengthDay(plan, p, d, week);
      await _dailyGoals(w, ex, d, week, rnd);
    } else if (p.type == PlanType.cardioCore && !skip) {
      await _coreDay(plan, p, d, week);
      final kinds = ['caminhada', 'bike', 'elíptico'];
      final min = 30.0 + rnd.nextInt(11);
      final kind = kinds[(d.day + week) % 3];
      await cardio.add(d, CardioSession(
        dayId: 0,
        type: kind,
        durationMin: min,
        kcal: (min * (kind == 'caminhada' ? 6.2 : 7.4)).roundToDouble(),
        avgHr: 128 + rnd.nextInt(14),
        maxHr: 150 + rnd.nextInt(16),
        distanceKm: kind == 'caminhada'
            ? double.parse((min / 10.5).toStringAsFixed(2))
            : null,
        steps: kind == 'caminhada' ? (min * 118).round() : null,
      ));
    } else if (d.weekday == DateTime.saturday && week.isOdd) {
      final min = 28.0 + rnd.nextInt(8);
      await cardio.add(d, CardioSession(
        dayId: 0,
        type: 'corrida',
        durationMin: min,
        kcal: (min * 9.6).roundToDouble(),
        avgHr: 148 + rnd.nextInt(10),
        maxHr: 172 + rnd.nextInt(8),
        distanceKm: double.parse((min / 6.4).toStringAsFixed(2)),
        steps: (min * 160).round(),
      ));
    } else if (p.type == PlanType.rest) {
      await w.setRest(d, true);
    }
  }

  // Hoje: metas do dia (uma feita, uma ousada pendente); o treino da ficha
  // fica por fazer.
  await w.addGoal(date: today, exerciseId: ex['Flexão']!, target: 30);
  await w.logDone(date: today, exerciseId: ex['Flexão']!, done: 30, effort: 7);
  await w.addGoal(
      date: today, exerciseId: ex['Prancha']!, target: 60, bold: true);
  await _assessments(db, body, today);
  await body.saveGoal(const BodyGoal(metric: 'gordura_pct', target: 22));

  await db.insert('config', {'chave': _flagKey, 'valor': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace);
}

/// Dupla progressão: as reps sobem semana a semana até o topo da faixa e,
/// na semana seguinte, a carga sobe e as reps voltam ao começo.
(double?, double) _loadAndReps(PlanItem it, int week) {
  final min = it.repsMin ?? 10;
  final max = it.repsMax ?? min;
  final span = max - min;
  final steps = span <= 0 ? 1 : (span / 2).ceil() + 1;
  final cycle = week ~/ steps;
  final reps = (min + (week % steps) * 2).clamp(min, max).toDouble();
  final base = _baseLoad[it.exercise.name];
  if (base == null || it.incrementKg == 0) return (null, reps);
  return (base + cycle * it.incrementKg, reps);
}

Future<void> _strengthDay(
    PlanRepository plan, WorkoutPlan p, DateTime d, int week) async {
  for (final it in p.items) {
    final (load, reps) = _loadAndReps(it, week);
    for (var n = 1; n <= it.sets; n++) {
      // a última série às vezes sai com uma rep a menos
      final r = n == it.sets &&
              week.isOdd &&
              reps > (it.repsMin ?? 0) &&
              reps < (it.repsMax ?? 0)
          ? reps - 1
          : reps;
      await plan.saveSet(
          date: d,
          planItemId: it.id,
          exerciseId: it.exercise.id!,
          number: n,
          loadKg: load,
          reps: r);
    }
  }
}

Future<void> _coreDay(
    PlanRepository plan, WorkoutPlan p, DateTime d, int week) async {
  for (final it in p.items) {
    final min = it.repsMin ?? 8 + week;
    final max = it.repsMax ?? 8 + week;
    final reps = (min + week * (max - min) / 7).roundToDouble();
    for (var n = 1; n <= it.sets; n++) {
      await plan.saveSet(
          date: d,
          planItemId: it.id,
          exerciseId: it.exercise.id!,
          number: n,
          loadKg: null,
          reps: reps);
    }
  }
}

Future<void> _dailyGoals(WorkoutRepository w, Map<String, int> ex, DateTime d,
    int week, Random rnd) async {
  final target = 18.0 + week * 2;
  await w.addGoal(date: d, exerciseId: ex['Flexão']!, target: target);
  final hit = rnd.nextDouble() < 0.85;
  await w.logDone(
      date: d,
      exerciseId: ex['Flexão']!,
      done: hit ? target : target - 4,
      effort: 6 + rnd.nextInt(3));
  if (d.weekday == DateTime.wednesday) {
    final secs = 40.0 + week * 5;
    await w.addGoal(date: d, exerciseId: ex['Prancha']!, target: secs);
    await w.logDone(
        date: d, exerciseId: ex['Prancha']!, done: secs, effort: 7);
  }
}

/// Cinco avaliações mensais com evolução coerente com a avaliação de exemplo
/// da instalação nova, que é movida para 7 semanas atrás.
Future<void> _assessments(
    Database db, BodyRepository body, DateTime today) async {
  String day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  await db.update('avaliacao_corporal',
      {'data': day(today.subtract(const Duration(days: 49)))},
      where: 'data = ?', whereArgs: ['2026-10-05']);

  final types = {
    for (final r in await db.query('medida_tipo')) r['nome'] as String: r['id'] as int
  };
  // (dias atrás, peso, gordura %, músculo %, cintura, quadril, abdômen)
  const rows = [
    (161, 67.4, 28.6, 50.1, 76.0, 101.5, 83.0),
    (133, 66.3, 27.6, 50.6, 75.0, 101.0, 81.5),
    (105, 65.2, 26.5, 51.2, 74.0, 100.0, 80.0),
    (77, 64.2, 25.5, 51.8, 73.0, 99.5, 78.5),
    (7, 62.6, 23.7, 53.0, 71.0, 98.0, 76.0),
  ];
  for (final (ago, kg, fat, muscle, waist, hip, abd) in rows) {
    await body.save(BodyAssessment(
      date: today.subtract(Duration(days: ago)),
      origin: ago == 7 ? 'academia' : 'balança',
      values: {
        'peso_kg': kg,
        'altura_cm': 167,
        'gordura_pct': fat,
        'massa_muscular_pct': muscle,
        'agua_pct': 50.5 + (28.6 - fat) / 2,
        'gordura_visceral': fat > 26 ? 6 : 5,
        'tmb_kcal': (1320 + (muscle - 50) * 22).roundToDouble(),
        'fc_repouso': ago > 100 ? 68 : 63,
      },
      measures: {
        if (types['Cintura'] != null) types['Cintura']!: waist,
        if (types['Quadril'] != null) types['Quadril']!: hip,
        if (types['Abdômen'] != null) types['Abdômen']!: abd,
      },
    ));
  }
}
