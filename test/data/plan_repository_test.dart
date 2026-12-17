import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folego/core/db/catalog_seed.dart';
import 'package:folego/core/db/database.dart';
import 'package:folego/core/db/ficha_seed.dart';
import 'package:folego/core/db/schema.dart';
import 'package:folego/domain/exercise_images.dart';
import 'package:folego/domain/models.dart';
import 'package:folego/features/catalog/catalog_repository.dart';
import 'package:folego/features/plan/plan_repository.dart';
import 'package:folego/features/settings/backup_service.dart';
import 'package:folego/features/today/workout_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_db.dart';

void main() {
  late Database db;
  late WorkoutRepository workouts;
  late PlanRepository plans;

  setUp(() async {
    db = await openTestDb();
    workouts = WorkoutRepository(db);
    plans = PlanRepository(db, workouts);
    await seedFicha(db);
  });

  tearDown(() => db.close());

  group('seed da ficha', () {
    test('7 dias na ordem, com tipos e exercícios', () async {
      final all = await plans.plans();
      expect(all.map((p) => p.weekday), [1, 2, 3, 4, 5, 6, 7]);
      expect(all.map((p) => p.type), [
        PlanType.strength,
        PlanType.cardioCore,
        PlanType.strength,
        PlanType.cardioCore,
        PlanType.strength,
        PlanType.rest,
        PlanType.rest,
      ]);
      expect(all.map((p) => p.items.length), [5, 5, 5, 5, 5, 0, 0]);
      expect(all.map((p) => p.dailyGoal), [5, 5, 5, 5, 5, 0, 0]);
      // pelo menos 10 opções (principal + substitutos) em todo dia de treino
      for (final p in all.where((p) => p.type != PlanType.rest)) {
        expect(p.items.fold(0, (n, i) => n + i.options.length),
            greaterThanOrEqualTo(10), reason: p.name);
        expect(p.items.every((i) => i.substitutes.length >= 2), isTrue,
            reason: p.name);
      }
      expect(all[1].items.last.exercise.name, 'Flexão inclinada ou de joelhos');
      final goblet = all[0].items.first;
      expect(goblet.exercise.name, 'Agachamento goblet');
      expect(goblet.prescription, '3 × 10–12');
      expect(goblet.restSec, 180);
      expect(goblet.substitutes.map((e) => e.name),
          ['Leg press', 'Agachamento no Smith']);
      expect(all[1].cardioLabel, '30–40 min');
      expect(all[1].items.last.prescription, '3 × perto da falha');
      expect(all[2].items[3].prescription, '3 × 10 por perna');
      expect(all[2].items.first.incrementKg, 5);
    });

    test('reaproveita exercícios do catálogo e todos têm imagem', () async {
      final flexao = await db.query('exercicio', where: "nome = 'Flexão'");
      expect(flexao, hasLength(1));
      expect(flexao.first['ativo'], 1); // continua nas metas diárias
      expect(flexao.first['imagem'], 'flexao');
      final semImagem = await db.rawQuery('''
SELECT e.nome FROM exercicio e WHERE e.imagem IS NULL AND (
  e.id IN (SELECT exercicio_id FROM ficha_exercicio) OR
  e.id IN (SELECT exercicio_id FROM ficha_substituto))''');
      expect(semImagem, isEmpty);
      final novos =
          await db.query('exercicio', where: "nome = 'Agachamento goblet'");
      expect(novos.single['ativo'], 0);
    });

    test('quinta é cópia independente da terça', () async {
      final all = await plans.plans();
      await plans.deleteItem(all[1].items.first.id!);
      final again = await plans.plans();
      expect(again[1].items, hasLength(4));
      expect(again[3].items, hasLength(5));
    });

    test('não duplica se rodar de novo', () async {
      await seedFicha(db);
      expect(await plans.plans(), hasLength(7));
      final n = await db.rawQuery('SELECT COUNT(*) AS n FROM ficha_exercicio');
      expect(n.first['n'], 25);
    });

    test('todo exercício da ficha tem pictograma empacotado', () async {
      final rows = await db.rawQuery(
          'SELECT DISTINCT imagem FROM exercicio WHERE imagem IS NOT NULL');
      for (final r in rows) {
        expect(File('assets/exercises/${r['imagem']}.svg').existsSync(), isTrue,
            reason: '${r['imagem']}.svg');
      }
      for (final g in ['peito', 'costas', 'pernas', 'core', 'bracos', 'ombros',
          'gluteos', 'panturrilha', 'corpo_todo']) {
        expect(File('assets/exercises/_grupo_$g.svg').existsSync(), isTrue,
            reason: 'grupo $g');
      }
    });
  });

  group('edição da ficha', () {
    test('adicionar, reordenar e remover exercício', () async {
      final mon = (await plans.plans()).first;
      final abs = (await db.query('exercicio', where: "nome = 'Abdominal'"))
          .first['id'] as int;
      final id = await plans.addItem(mon.id!, abs);
      var items = (await plans.plans()).first.items;
      expect(items.last.id, id);
      await plans.reorderItems([id, ...items.where((i) => i.id != id).map((i) => i.id!)]);
      items = (await plans.plans()).first.items;
      expect(items.first.exercise.name, 'Abdominal');
      await plans.deleteItem(id);
      expect((await plans.plans()).first.items, hasLength(5));
    });

    test('mudar séries e reps', () async {
      final item = (await plans.plans()).first.items.first;
      await plans.updateItem(item.copyWith(sets: 5, repsMin: 5, repsMax: 8));
      final again = (await plans.plans()).first.items.first;
      expect(again.prescription, '5 × 5–8');
      expect(again.restSec, 180);
    });

    test('substitutos: adicionar, reordenar, remover e promover', () async {
      final item = (await plans.plans()).first.items.first;
      final subs = item.substitutes.map((e) => e.id!).toList();
      await plans.reorderSubstitutes(item.id!, subs.reversed.toList());
      var now = (await plans.plans()).first.items.first;
      expect(now.substitutes.first.name, 'Agachamento no Smith');
      await plans.removeSubstitute(item.id!, subs.first);
      now = (await plans.plans()).first.items.first;
      expect(now.substitutes, hasLength(1));
      await plans.addSubstitute(item.id!, subs.first);
      now = (await plans.plans()).first.items.first;
      expect(now.substitutes.last.id, subs.first);
      await plans.promoteSubstitute(item.id!, subs.first);
      now = (await plans.plans()).first.items.first;
      expect(now.exercise.name, 'Leg press');
      expect(now.substitutes.first.name, 'Agachamento goblet');
    });

    test('exercício na ficha não pode ser excluído do catálogo', () async {
      final catalog = CatalogRepository(db);
      final id =
          (await db.query('exercicio', where: "nome = 'Agachamento goblet'"))
              .first['id'] as int;
      expect(() => catalog.deleteExercise(id), throwsA(isA<CatalogException>()));
    });
  });

  group('séries', () {
    final mon1 = DateTime(2026, 11, 16);
    final mon2 = DateTime(2026, 11, 23);

    test('grava, regrava, referência da última vez e troca', () async {
      final item = (await plans.plans()).first.items.first;
      final ex = item.exercise.id!;
      for (var n = 1; n <= 4; n++) {
        await plans.saveSet(
            date: mon1, planItemId: item.id, exerciseId: ex, number: n,
            loadKg: 40, reps: 8);
      }
      await plans.saveSet(
          date: mon1, planItemId: item.id, exerciseId: ex, number: 4,
          loadKg: 40, reps: 7);
      final sets = await plans.setsFor(mon1);
      expect(sets, hasLength(4));
      expect(sets.last.reps, 7);

      final last = await plans.lastSession(ex, mon2);
      expect(last!.date, mon1);
      expect(last.sets.map((s) => s.reps), [8, 8, 8, 7]);
      expect(await plans.lastSession(ex, mon1), isNull);

      final sub = item.substitutes.first.id!;
      await plans.moveSets(mon1, item.id!, ex, sub);
      expect((await plans.setsFor(mon1)).every((s) => s.exerciseId == sub), isTrue);
      expect(await plans.lastSession(ex, mon2), isNull);

      await plans.deleteSet(mon1, sub, 4);
      expect(await plans.setsFor(mon1), hasLength(3));
    });

    test('séries contam na sequência e geram recorde de carga', () async {
      final item = (await plans.plans()).first.items.first;
      final ex = item.exercise.id!;
      await plans.saveSet(date: mon1, planItemId: item.id, exerciseId: ex,
          number: 1, loadKg: 40, reps: 10);
      await plans.saveSet(date: mon2, planItemId: item.id, exerciseId: ex,
          number: 1, loadKg: 42.5, reps: 8);
      expect(await workouts.activeDays(), containsAll([mon1, mon2]));
      final recs = await plans.loadRecords();
      expect(recs.single.record.value, 42.5);
      expect(recs.single.isLoad, isTrue);
      expect(await plans.loadSeries(ex), [(mon1, 40.0), (mon2, 42.5)]);
      expect(await plans.tonnage(mon1, mon2), 40 * 10 + 42.5 * 8);
    });

    test('remover da ficha mantém o histórico de séries', () async {
      final item = (await plans.plans()).first.items.first;
      await plans.saveSet(date: mon1, planItemId: item.id,
          exerciseId: item.exercise.id!, number: 1, loadKg: 40, reps: 10);
      await plans.deleteItem(item.id!);
      final sets = await plans.setsFor(mon1);
      expect(sets.single.planItemId, isNull);
    });

    test('backup leva a ficha e as séries', () async {
      final item = (await plans.plans()).first.items.first;
      await plans.saveSet(date: mon1, planItemId: item.id,
          exerciseId: item.exercise.id!, number: 1, loadKg: 40, reps: 10);
      final backup = BackupService(db);
      final data = await backup.exportData();
      await db.delete('ficha_treino');
      await backup.importData(data);
      expect(await plans.plans(), hasLength(7));
      expect(await plans.setsFor(mon1), hasLength(1));
    });
  });

  test('migração v3 → v4 soma o 5º exercício de core sem duplicar', () async {
    sqfliteFfiInit();
    final path = '${Directory.systemTemp.createTempSync().path}/v3.db';
    final v3 = await databaseFactoryFfi.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 3, onCreate: (d, _) => migrate(d, 0, 3)));
    // simula a ficha antiga (4 itens nos dias de core) com uma série lançada
    await v3.rawDelete('''
DELETE FROM ficha_exercicio WHERE ordem = 4 AND ficha_treino_id IN
  (SELECT id FROM ficha_treino WHERE tipo = 'cardio_core')''');
    final before = await PlanRepository(v3, WorkoutRepository(v3)).plans();
    expect(before[1].items, hasLength(4));
    final it = before[1].items.first;
    await PlanRepository(v3, WorkoutRepository(v3)).saveSet(
        date: DateTime(2026, 12, 9), planItemId: it.id,
        exerciseId: it.exercise.id!, number: 1, loadKg: null, reps: 20);
    await v3.close();

    final v4 = await openWithFactory(databaseFactoryFfi, path);
    final repo = PlanRepository(v4, WorkoutRepository(v4));
    final after = await repo.plans();
    expect(after[1].items.map((i) => i.exercise.name).last, 'Russian twist');
    expect(after[1].items, hasLength(5));
    expect(after[3].items, hasLength(5));
    expect(after[1].items.last.substitutes.map((e) => e.name),
        ['Escalador', 'Prancha com toque no ombro']);
    expect(await repo.setsFor(DateTime(2026, 12, 9)), hasLength(1));
    await addCoreFifthExercise(v4);
    expect((await repo.plans())[1].items, hasLength(5));
    await v4.close();
  });

  test('migração v2 → v3 mantém dados e grava a ficha', () async {
    sqfliteFfiInit();
    final path = '${Directory.systemTemp.createTempSync().path}/v2.db';
    final v2 = await databaseFactoryFfi.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 2,
            onCreate: (d, _) => migrate(d, 0, 2)));
    final w = WorkoutRepository(v2);
    final flexao = (await v2.query('exercicio', where: "nome = 'Flexão'"))
        .first['id'] as int;
    final prancha = (await v2.query('exercicio', where: "nome = 'Prancha'"))
        .first['id'] as int;
    await w.logDone(date: DateTime(2026, 11, 1), exerciseId: flexao, done: 30);
    await v2.close();

    final v3 = await openWithFactory(databaseFactoryFfi, path);
    expect(await v3.getVersion(), schemaVersion);
    expect(await WorkoutRepository(v3).recentDone(flexao, DateTime(2026, 12)),
        [30]);
    expect(await v3.query('avaliacao_corporal'), hasLength(1));
    final p = await PlanRepository(v3, WorkoutRepository(v3)).plans();
    expect(p, hasLength(7));
    expect(p[0].items.last.exercise.id, prancha);
    await v3.close();
  });

  test('migração v4 → v5 dobra só os descansos padrão e soma o catálogo extra',
      () async {
    sqfliteFfiInit();
    final path = '${Directory.systemTemp.createTempSync().path}/v4.db';
    final v4 = await databaseFactoryFfi.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 4, onCreate: (d, _) => migrate(d, 0, 4)));
    // a ficha da v4 tinha os descansos antigos; um deles mudado à mão
    final items = await v4.query('ficha_exercicio', orderBy: 'id');
    Future<void> rest(int i, int sec) => v4.update(
        'ficha_exercicio', {'descanso_seg': sec},
        where: 'id = ?', whereArgs: [items[i]['id']]);
    await rest(0, 150);
    await rest(1, 75);
    await rest(2, 100);
    await rest(3, 60);
    await rest(4, 45);
    await v4.update('ficha_treino', {'observacao': oldMondayNote},
        where: 'dia_semana = 1');
    expect(await v4.query('exercicio', where: "nome = 'Superman'"), isEmpty);
    await v4.close();

    final v5 = await openWithFactory(databaseFactoryFfi, path);
    expect(await v5.getVersion(), schemaVersion);
    final after = await v5.query('ficha_exercicio', orderBy: 'id');
    expect([for (final r in after.take(5)) r['descanso_seg']],
        [240, 150, 100, 120, 90]);
    final monday = await v5.query('ficha_treino', where: 'dia_semana = 1');
    expect(monday.first['observacao'], mondayNote);
    for (final e in extraExercises.entries) {
      final rows = await v5.query('exercicio',
          where: 'nome = ?', whereArgs: [e.key]);
      expect(rows, hasLength(1), reason: e.key);
      expect(rows.first['ativo'], 0);
      expect(rows.first['unidade'], e.value.$1);
      expect(rows.first['imagem'], exerciseImageKey(e.key));
    }
    // fora da ficha: só aparecem para adicionar no editor
    final inPlan = await v5.rawQuery('''
SELECT COUNT(*) AS n FROM ficha_exercicio f JOIN exercicio e
  ON e.id = f.exercicio_id WHERE e.nome = 'Superman' ''');
    expect(inPlan.first['n'], 0);
    await v5.close();
  });

  test('exercícios extras: 35, todos com pictograma próprio', () {
    expect(extraExercises, hasLength(35));
    for (final name in extraExercises.keys) {
      final key = exerciseImageKey(name);
      expect(File('assets/exercises/$key.svg').existsSync(), isTrue,
          reason: '$key.svg');
      expect(fichaExercises.containsKey(name), isFalse, reason: name);
    }
  });

  test('séries do extrato no período', () async {
    final monday = (await plans.plans()).first;
    final it = monday.items.first;
    await plans.saveSet(date: DateTime(2026, 11, 16), planItemId: it.id,
        exerciseId: it.exercise.id!, number: 1, loadKg: 40, reps: 10);
    await plans.saveSet(date: DateTime(2026, 11, 23), planItemId: it.id,
        exerciseId: it.exercise.id!, number: 1, loadKg: 42, reps: 8);
    final sets = await plans.statementSets(
        DateTime(2026, 11, 16), DateTime(2026, 11, 22));
    expect(sets, hasLength(1));
    expect(sets.first.exerciseName, 'Agachamento goblet');
    expect(sets.first.loadKg, 40);
    expect(sets.first.planItemId, it.id);
    expect(await plans.trainingDates(),
        [DateTime(2026, 11, 16), DateTime(2026, 11, 23)]);
  });
}
