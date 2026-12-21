// Percorre as telas em 320 dp com fonte 1,3x e falha em qualquer overflow
// ou exceção de layout. Rode ao mexer em layouts.
import 'package:flutter_test/flutter_test.dart';
import 'package:folego/core/db/ficha_seed.dart';
import 'package:folego/domain/models.dart';
import 'package:folego/features/body/body_repository.dart';
import 'package:folego/features/cardio/cardio_repository.dart';
import 'package:folego/features/plan/plan_repository.dart';
import 'package:folego/features/today/workout_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('todas as telas cabem em 320 dp com fonte 1,3x', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final db = await openWidgetDb();
    final w = WorkoutRepository(db);
    final c = CardioRepository(db, w);
    final b = BodyRepository(db);
    final ids = {
      for (final r in await db.query('exercicio')) r['nome']: r['id'] as int
    };
    for (var d = 1; d <= 17; d++) {
      final day = DateTime(2026, 11, d);
      await w.addGoal(
          date: day, exerciseId: ids['Flexão']!, target: 20.0 + d, bold: d.isOdd);
      await w.logDone(date: day, exerciseId: ids['Flexão']!, done: 18.0 + d, effort: 6);
      await w.logDone(date: day, exerciseId: ids['Prancha']!, done: 40.0 + d * 5);
      await c.add(day, CardioSession(
          dayId: 0, type: 'corrida', durationMin: 30, kcal: 300, avgHr: 140,
          maxHr: 170, distanceKm: 5.25, steps: 6000));
    }
    await w.addGoal(date: DateTime(2026, 11, 18), exerciseId: ids['Agachamento']!, target: 40, bold: true);
    await w.setRest(DateTime(2026, 11, 10), true);
    final cintura = (await db.query('medida_tipo', where: "nome = 'Cintura'")).first['id'] as int;
    final quadril = (await db.query('medida_tipo', where: "nome = 'Quadril'")).first['id'] as int;
    for (var m = 6; m <= 11; m++) {
      await b.save(BodyAssessment(
        date: DateTime(2026, m, 5),
        origin: 'balança',
        values: {
          'peso_kg': 84.0 - m,
          'gordura_pct': 24.0 - m / 2,
          'massa_muscular_pct': 60 + m / 10,
          'agua_pct': 55,
          'gordura_visceral': 9,
          'tmb_kcal': 1750,
          'fc_repouso': 60,
        },
        measures: {cintura: 95.0 - m, quadril: 101},
      ));
    }
    await b.saveGoal(const BodyGoal(metric: 'peso_kg', target: 75));
    // Ficha com séries numa segunda e numa quarta (o "hoje" do teste).
    await seedFicha(db);
    final plan = PlanRepository(db, w);
    final plans = await plan.plans();
    for (final (date, wd) in [(DateTime(2026, 11, 16), 1), (DateTime(2026, 11, 11), 3)]) {
      for (final item in plans[wd - 1].items) {
        for (var n = 1; n <= item.sets; n++) {
          await plan.saveSet(
              date: date,
              planItemId: item.id,
              exerciseId: item.exercise.id!,
              number: n,
              loadKg: wd == 1 ? 40 : null,
              reps: (item.repsMax ?? 15).toDouble());
        }
      }
    }
    await pumpApp(tester, db);

    for (final tab in ['Hoje', 'Lançar', 'Corpo', 'Evolução', 'Mais']) {
      await tester.tap(find.text(tab).last);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'aba $tab');
    }

    final assessmentId =
        (await db.query('avaliacao_corporal', orderBy: 'data DESC')).first['id'];
    final routes = [
      '/cardio',
      '/avaliacao/nova',
      '/avaliacao/$assessmentId',
      '/avaliacao/$assessmentId/editar',
      '/comparar',
      '/extrato',
      '/extrato/2026-11-09',
      '/mais/perfil',
      '/mais/metas-corporais',
      '/mais/exercicios',
      '/mais/medidas',
      '/mais/regra',
      '/mais/semana',
      '/mais/backup',
      '/mais/sobre',
      '/treino',
      '/mais/ficha',
      '/mais/cronometro',
    ];
    for (final r in routes) {
      final ctx = tester.element(find.byType(Scaffold).first);
      GoRouter.of(ctx).push(r);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'rota $r');
      GoRouter.of(ctx).pop();
      await settle(tester);
    }

    // Treino de uma segunda (musculação, com sugestão de carga) e o editor
    // de um exercício da ficha.
    var ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/treino', extra: DateTime(2026, 11, 23));
    await settle(tester);
    expect(find.textContaining('Suba a carga'), findsWidgets);
    // Centraliza o chip antes de tocar (no topo ele fica sob o cabeçalho).
    final legPress = find.text('Leg press').first;
    await Scrollable.ensureVisible(tester.element(legPress), alignment: 0.5);
    await tester.pump();
    await tester.tap(legPress);
    await tester.pump();
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'trocar exercício');
    expect(find.text('no lugar de Agachamento goblet'), findsOneWidget);
    // Fora do dia de hoje: lança sem abrir o cronômetro de descanso.
    await tester.enterText(find.byKey(const Key('reps-1')).first, '10');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.byKey(const Key('descanso-tempo')), findsNothing);
    expect(tester.takeException(), isNull, reason: 'lançar série');
    expect(tester.takeException(), isNull, reason: 'treino de segunda');
    GoRouter.of(ctx).pop();
    await settle(tester);

    ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/mais/ficha');
    await settle(tester);
    await tapVisible(tester, find.text('Seg'));
    await settle(tester);
    await tapVisible(tester, find.text('Agachamento goblet'));
    await settle(tester);
    expect(find.text('Adicionar substituto'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'editor de item');
    await tapVisible(tester, find.text('Salvar'));
    await settle(tester);
    expect(find.text('Adicionar substituto'), findsNothing);
    GoRouter.of(ctx).pop();
    await settle(tester);

    // Folha de troca de treino (Hoje).
    await tester.tap(find.text('Hoje').last);
    await settle(tester);
    await tapVisible(tester, find.byKey(const Key('trocar-treino')));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'trocar treino');
    await tester.tap(find.byKey(const ValueKey('troca-1')));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'troca inversa');
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    // Lançar cardio na aba Lançar.
    await tester.tap(find.text('Lançar').last);
    await settle(tester);
    await tester.tap(find.text('Cardio').first);
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'lançar cardio');

    await db.close();
  });
}
