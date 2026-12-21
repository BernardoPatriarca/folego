// Trocar o treino do dia (ex.: hoje o de quarta, e na quarta o de segunda).
import 'package:flutter_test/flutter_test.dart';
import 'package:folego/core/db/ficha_seed.dart';
import 'package:folego/features/plan/plan_repository.dart';
import 'package:folego/features/today/workout_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('troca o treino de segunda com o de quarta e desfaz',
      (tester) async {
    final db = await openWidgetDb();
    await seedFicha(db);
    final repo = PlanRepository(db, WorkoutRepository(db));
    final monday = DateTime(2026, 11, 16);
    final wednesday = DateTime(2026, 11, 18);
    await pumpApp(tester, db, now: () => DateTime(2026, 11, 16, 9));

    expect(find.text('Superior A (empurrar)'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('trocar-treino')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('troca-3')));
    await settle(tester);
    expect(find.byKey(const Key('troca-inversa')), findsOneWidget);
    await tester.tap(find.text('Trocar'));
    await settle(tester);

    expect(await repo.swapFor(monday), 3);
    expect(await repo.swapFor(wednesday), 1);
    expect((await repo.planFor(monday))!.name, 'Cardio + core');
    expect((await repo.planFor(wednesday))!.name, 'Superior A (empurrar)');
    expect(find.text('Trocado: treino de quarta em vez do de segunda'),
        findsOneWidget);
    expect(tester.takeException(), isNull);

    // a tela do treino mostra o treino trocado
    final ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/treino');
    await settle(tester);
    expect(find.text('CARDIO + CORE'), findsOneWidget);
    GoRouter.of(ctx).pop();
    await settle(tester);

    // desfazer volta os dois dias ao normal
    await tapVisible(tester, find.byKey(const Key('trocar-treino')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('troca-1')));
    await settle(tester);
    await tester.tap(find.text('Trocar'));
    await settle(tester);
    expect(await repo.swapFor(monday), isNull);
    expect(await repo.swapFor(wednesday), isNull);
    expect(find.text('Superior A (empurrar)'), findsOneWidget);
    await db.close();
  });

  testWidgets('depois da meia-noite (até 3h) ainda vale o treino de ontem',
      (tester) async {
    final db = await openWidgetDb();
    await seedFicha(db);
    // terça 00:40 → ainda é segunda no app
    await pumpApp(tester, db, now: () => DateTime(2026, 11, 17, 0, 40));
    expect(find.text('Superior A (empurrar)'), findsOneWidget);
    await db.close();
  });

  testWidgets('corrige a carga de um dia anterior e marca dia esquecido',
      (tester) async {
    final db = await openWidgetDb();
    await seedFicha(db);
    final w = WorkoutRepository(db);
    final repo = PlanRepository(db, w);
    final monday = DateTime(2026, 11, 16);
    final it = (await repo.planFor(monday))!.items.first;
    for (var n = 1; n <= 2; n++) {
      await repo.saveSet(date: monday, planItemId: it.id,
          exerciseId: it.exercise.id!, number: n, loadKg: 69, reps: 8);
    }
    // quarta, 18/11: abre o treino de segunda pela Evolução
    await pumpApp(tester, db, now: () => DateTime(2026, 11, 18, 9));
    await tester.tap(find.text('Evolução').last);
    await settle(tester);
    final cal = find.byKey(const ValueKey('cal-16'));
    await tester.dragUntilVisible(
        cal, find.byType(ListView).first, const Offset(0, -200));
    await tapVisible(tester, cal);
    await settle(tester);
    expect(find.text('TREINO DE 16/11'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('carga-1')).first, '59');
    await tester.enterText(find.byKey(const Key('reps-1')).first, '8');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    final sets = await repo.setsFor(monday);
    expect(sets.firstWhere((s) => s.number == 1).loadKg, 59);
    expect(sets.firstWhere((s) => s.number == 2).loadKg, 69);
    expect(find.textContaining('DESCANSO'), findsNothing);

    // terça (17/11) esquecida: marcar "treinei" renova a sequência
    expect(await w.activeDays(), {monday});
    await w.setTrained(DateTime(2026, 11, 17), true);
    expect(await w.activeDays(), {monday, DateTime(2026, 11, 17)});
    await w.setTrained(DateTime(2026, 11, 17), false);
    expect(await w.activeDays(), {monday});
    await db.close();
  });

  testWidgets('switch "Treinei neste dia" no treino sem séries', (tester) async {
    final db = await openWidgetDb();
    await seedFicha(db);
    final w = WorkoutRepository(db);
    await pumpApp(tester, db, now: () => DateTime(2026, 11, 18, 9));
    final ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/treino', extra: DateTime(2026, 11, 17));
    await settle(tester);
    final sw = find.byKey(const Key('marcar-treinado'));
    await tester.dragUntilVisible(
        sw, find.byType(ListView).first, const Offset(0, -300));
    await tapVisible(tester, sw);
    await settle(tester);
    expect(await w.markedDays(), {DateTime(2026, 11, 17)});
    expect(tester.takeException(), isNull);
    await db.close();
  });
}
