// Ficha de treino semanal (treinos, exercícios, substitutos) e séries.
import 'package:sqflite/sqflite.dart';

import '../../core/db/mappers.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../../domain/weekly_statement.dart';
import '../today/workout_repository.dart';

class PlanRepository {
  PlanRepository(this.db, this.workouts);
  final Database db;
  final WorkoutRepository workouts;

  // ---------- Ficha ----------

  /// Os treinos da semana (segunda a domingo), com exercícios e substitutos.
  Future<List<WorkoutPlan>> plans() async {
    final planRows = await db.query('ficha_treino', orderBy: 'dia_semana');
    if (planRows.isEmpty) return const [];
    final exRows = await db.query('exercicio');
    final exercises = {
      for (final r in exRows) r['id'] as int: exerciseFromRow(r)
    };
    final subRows = await db.query('ficha_substituto', orderBy: 'ordem, id');
    final subs = <int, List<Exercise>>{};
    for (final r in subRows) {
      final e = exercises[r['exercicio_id'] as int];
      if (e == null) continue;
      (subs[r['ficha_exercicio_id'] as int] ??= []).add(e);
    }
    final itemRows = await db.query('ficha_exercicio', orderBy: 'ordem, id');
    final items = <int, List<PlanItem>>{};
    for (final r in itemRows) {
      final e = exercises[r['exercicio_id'] as int];
      if (e == null) continue;
      (items[r['ficha_treino_id'] as int] ??= [])
          .add(planItemFromRow(r, e, subs[r['id'] as int] ?? const []));
    }
    return [
      for (final r in planRows)
        planFromRow(r, items[r['id'] as int] ?? const []),
    ];
  }

  /// Treino de [date]: o do dia da semana ou o da troca feita para a data
  /// (`null` se a ficha não tiver).
  Future<WorkoutPlan?> planFor(DateTime date) async {
    final all = await plans();
    final weekday = await swapFor(date) ?? date.weekday;
    return all.where((p) => p.weekday == weekday).firstOrNull;
  }

  // ---------- Troca de treino (só para uma data) ----------

  static String _swapKey(DateTime date) => 'troca_treino:${toIsoDate(date)}';

  /// Dia da semana cujo treino vale em [date], se houve troca.
  Future<int?> swapFor(DateTime date) async {
    final rows = await db.query('config',
        where: 'chave = ?', whereArgs: [_swapKey(date)]);
    return rows.isEmpty ? null : int.tryParse(rows.first['valor'] as String);
  }

  /// Faz o treino de [weekday] em [date] (`null` ou o próprio dia da semana
  /// desfaz a troca). A ficha não muda.
  Future<void> setSwap(DateTime date, int? weekday) async {
    if (weekday == null || weekday == date.weekday) {
      await db.delete('config',
          where: 'chave = ?', whereArgs: [_swapKey(date)]);
      return;
    }
    await db.insert('config', {'chave': _swapKey(date), 'valor': '$weekday'},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Cria ou atualiza o treino do dia da semana (cabeçalho).
  Future<void> savePlan(WorkoutPlan p) async {
    final row = {
      'dia_semana': p.weekday,
      'nome': p.name.trim(),
      'tipo': p.type.db,
      'cardio_min_min': p.cardioMinMin,
      'cardio_min_max': p.cardioMinMax,
      'observacao': (p.note?.trim().isEmpty ?? true) ? null : p.note!.trim(),
    };
    if (p.id == null) {
      await db.insert('ficha_treino', row,
          conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await db.update('ficha_treino', row, where: 'id = ?', whereArgs: [p.id]);
    }
  }

  /// Adiciona [exerciseId] no fim do treino. Devolve o id do item.
  Future<int> addItem(int planId, int exerciseId,
      {int sets = 3, int? repsMin = 8, int? repsMax = 12, int restSec = 75}) {
    return db.transaction((txn) async {
      final m = await txn.rawQuery(
          'SELECT MAX(ordem) AS m FROM ficha_exercicio WHERE ficha_treino_id = ?',
          [planId]);
      final order = ((m.first['m'] as num?) ?? -1).toInt() + 1;
      return txn.insert('ficha_exercicio', {
        'ficha_treino_id': planId,
        'exercicio_id': exerciseId,
        'ordem': order,
        'series': sets,
        'reps_min': repsMin,
        'reps_max': repsMax,
        'descanso_seg': restSec,
      });
    });
  }

  Future<void> updateItem(PlanItem item) => db.update(
      'ficha_exercicio', planItemToRow(item),
      where: 'id = ?', whereArgs: [item.id]);

  /// Remove o exercício da ficha. As séries já registradas ficam no histórico.
  Future<void> deleteItem(int itemId) =>
      db.delete('ficha_exercicio', where: 'id = ?', whereArgs: [itemId]);

  /// Grava a nova ordem dos itens (lista de ids na ordem desejada).
  Future<void> reorderItems(List<int> itemIds) async {
    await db.transaction((txn) async {
      for (var i = 0; i < itemIds.length; i++) {
        await txn.update('ficha_exercicio', {'ordem': i},
            where: 'id = ?', whereArgs: [itemIds[i]]);
      }
    });
  }

  /// Troca o exercício principal de um item (o antigo vira 1º substituto).
  Future<void> promoteSubstitute(int itemId, int exerciseId) async {
    await db.transaction((txn) async {
      final row = await txn.query('ficha_exercicio',
          columns: ['exercicio_id'], where: 'id = ?', whereArgs: [itemId]);
      if (row.isEmpty) return;
      final oldMain = row.first['exercicio_id'] as int;
      if (oldMain == exerciseId) return;
      final subs = await txn.query('ficha_substituto',
          where: 'ficha_exercicio_id = ?',
          whereArgs: [itemId],
          orderBy: 'ordem, id');
      final ids = [
        oldMain,
        for (final s in subs)
          if (s['exercicio_id'] != exerciseId) s['exercicio_id'] as int,
      ];
      await txn.update('ficha_exercicio', {'exercicio_id': exerciseId},
          where: 'id = ?', whereArgs: [itemId]);
      await _writeSubs(txn, itemId, ids);
    });
  }

  Future<void> addSubstitute(int itemId, int exerciseId) async {
    await db.transaction((txn) async {
      final m = await txn.rawQuery(
          'SELECT MAX(ordem) AS m FROM ficha_substituto WHERE ficha_exercicio_id = ?',
          [itemId]);
      await txn.insert(
          'ficha_substituto',
          {
            'ficha_exercicio_id': itemId,
            'exercicio_id': exerciseId,
            'ordem': ((m.first['m'] as num?) ?? -1).toInt() + 1,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Future<void> removeSubstitute(int itemId, int exerciseId) => db.delete(
      'ficha_substituto',
      where: 'ficha_exercicio_id = ? AND exercicio_id = ?',
      whereArgs: [itemId, exerciseId]);

  /// Grava a nova ordem de preferência dos substitutos.
  Future<void> reorderSubstitutes(int itemId, List<int> exerciseIds) =>
      db.transaction((txn) => _writeSubs(txn, itemId, exerciseIds));

  Future<void> _writeSubs(
      DatabaseExecutor txn, int itemId, List<int> exerciseIds) async {
    await txn.delete('ficha_substituto',
        where: 'ficha_exercicio_id = ?', whereArgs: [itemId]);
    for (var i = 0; i < exerciseIds.length; i++) {
      await txn.insert('ficha_substituto', {
        'ficha_exercicio_id': itemId,
        'exercicio_id': exerciseIds[i],
        'ordem': i,
      });
    }
  }

  // ---------- Séries ----------

  Future<List<SetLog>> setsFor(DateTime date) async {
    final rows = await db.rawQuery('''
SELECT s.* FROM serie s JOIN treino_dia d ON d.id = s.treino_dia_id
WHERE d.data = ? ORDER BY s.numero''', [toIsoDate(date)]);
    return rows.map(setFromRow).toList();
  }

  /// Grava (ou regrava) a série [number] de [exerciseId] no dia.
  Future<void> saveSet({
    required DateTime date,
    required int? planItemId,
    required int exerciseId,
    required int number,
    required double? loadKg,
    required double reps,
  }) async {
    await db.transaction((txn) async {
      final dayId = await workouts.ensureDay(date, txn: txn);
      await txn.insert(
          'serie',
          {
            'treino_dia_id': dayId,
            'ficha_exercicio_id': planItemId,
            'exercicio_id': exerciseId,
            'numero': number,
            'carga_kg': loadKg,
            'reps': reps,
          },
          conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<void> deleteSet(DateTime date, int exerciseId, int number) async {
    await db.rawDelete('''
DELETE FROM serie WHERE exercicio_id = ? AND numero = ?
  AND treino_dia_id = (SELECT id FROM treino_dia WHERE data = ?)''',
        [exerciseId, number, toIsoDate(date)]);
  }

  /// Passa as séries do item no dia para outro exercício (botão "Trocar").
  Future<void> moveSets(
      DateTime date, int? planItemId, int fromExerciseId, int toExerciseId) {
    return db.rawUpdate('''
UPDATE OR REPLACE serie SET exercicio_id = ?
WHERE ficha_exercicio_id IS ? AND exercicio_id = ?
  AND treino_dia_id = (SELECT id FROM treino_dia WHERE data = ?)''',
        [toExerciseId, planItemId, fromExerciseId, toIsoDate(date)]);
  }

  /// Última sessão de [exerciseId] antes de [before] (a referência).
  Future<SetSession?> lastSession(int exerciseId, DateTime before) async {
    final last = await db.rawQuery('''
SELECT d.id, d.data FROM serie s JOIN treino_dia d ON d.id = s.treino_dia_id
WHERE s.exercicio_id = ? AND d.data < ?
ORDER BY d.data DESC LIMIT 1''', [exerciseId, toIsoDate(before)]);
    if (last.isEmpty) return null;
    final rows = await db.query('serie',
        where: 'treino_dia_id = ? AND exercicio_id = ?',
        whereArgs: [last.first['id'], exerciseId],
        orderBy: 'numero');
    return SetSession(
        date: fromIsoDate(last.first['data'] as String),
        sets: rows.map(setFromRow).toList());
  }

  // ---------- Evolução ----------

  /// Exercícios que têm alguma série registrada.
  Future<Set<int>> exercisesWithSets() async {
    final rows =
        await db.rawQuery('SELECT DISTINCT exercicio_id FROM serie');
    return rows.map((r) => r['exercicio_id'] as int).toSet();
  }

  /// (data, maior carga da sessão) de um exercício, em ordem de data.
  Future<List<(DateTime, double)>> loadSeries(int exerciseId) async {
    final rows = await db.rawQuery('''
SELECT d.data, MAX(s.carga_kg) AS c FROM serie s
JOIN treino_dia d ON d.id = s.treino_dia_id
WHERE s.exercicio_id = ? AND s.carga_kg IS NOT NULL
GROUP BY d.data ORDER BY d.data''', [exerciseId]);
    return [
      for (final r in rows)
        (fromIsoDate(r['data'] as String), (r['c'] as num).toDouble()),
    ];
  }

  /// Séries lançadas entre [from] e [to] (inclusive), para o extrato.
  Future<List<StatementSet>> statementSets(DateTime from, DateTime to) async {
    final rows = await db.rawQuery('''
SELECT d.data, s.exercicio_id, s.ficha_exercicio_id, s.carga_kg, s.reps,
       e.nome, e.unidade
FROM serie s JOIN treino_dia d ON d.id = s.treino_dia_id
JOIN exercicio e ON e.id = s.exercicio_id
WHERE d.data BETWEEN ? AND ?
ORDER BY d.data, s.ficha_exercicio_id, s.numero''',
        [toIsoDate(from), toIsoDate(to)]);
    return [
      for (final r in rows)
        StatementSet(
          date: fromIsoDate(r['data'] as String),
          exerciseId: r['exercicio_id'] as int,
          exerciseName: r['nome'] as String,
          unit: ExerciseUnit.fromDb(r['unidade'] as String),
          planItemId: r['ficha_exercicio_id'] as int?,
          loadKg: (r['carga_kg'] as num?)?.toDouble(),
          reps: (r['reps'] as num).toDouble(),
        ),
    ];
  }

  /// Datas (distintas, em ordem) com séries da ficha lançadas.
  Future<List<DateTime>> trainingDates() async {
    final rows = await db.rawQuery('''
SELECT DISTINCT d.data FROM serie s JOIN treino_dia d ON d.id = s.treino_dia_id
ORDER BY d.data''');
    return [for (final r in rows) fromIsoDate(r['data'] as String)];
  }

  /// Tonelagem (carga × reps) entre [from] e [to], inclusive.
  Future<double> tonnage(DateTime from, DateTime to) async {
    final rows = await db.rawQuery('''
SELECT SUM(s.carga_kg * s.reps) AS t FROM serie s
JOIN treino_dia d ON d.id = s.treino_dia_id
WHERE d.data BETWEEN ? AND ? AND s.carga_kg IS NOT NULL''',
        [toIsoDate(from), toIsoDate(to)]);
    return (rows.first['t'] as num?)?.toDouble() ?? 0;
  }

  /// Recordes de carga: sessões em que a maior carga do exercício superou
  /// todas as sessões anteriores (a primeira sessão não conta).
  Future<List<RecordView>> loadRecords() async {
    final rows = await db.rawQuery('''
SELECT s.exercicio_id AS eid, d.data, MAX(s.carga_kg) AS c
FROM serie s JOIN treino_dia d ON d.id = s.treino_dia_id
WHERE s.carga_kg IS NOT NULL AND s.carga_kg > 0
GROUP BY s.exercicio_id, d.data ORDER BY s.exercicio_id, d.data''');
    if (rows.isEmpty) return const [];
    final exRows = await db.query('exercicio');
    final exercises = {
      for (final r in exRows) r['id'] as int: exerciseFromRow(r)
    };
    final out = <RecordView>[];
    final best = <int, double>{};
    for (final r in rows) {
      final eid = r['eid'] as int;
      final load = (r['c'] as num).toDouble();
      final prev = best[eid];
      if (prev != null && load > prev && exercises[eid] != null) {
        out.add(RecordView(
          record: PersonalRecord(
              exerciseId: eid,
              value: load,
              date: fromIsoDate(r['data'] as String)),
          exercise: exercises[eid]!,
          isLoad: true,
        ));
      }
      if (prev == null || load > prev) best[eid] = load;
    }
    return out;
  }
}
