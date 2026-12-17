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
    await tester.tap(find.text('Trocar').last);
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
    expect(find.text('Cardio + core'), findsOneWidget);
    GoRouter.of(ctx).pop();
    await settle(tester);

    // desfazer volta os dois dias ao normal
    await tapVisible(tester, find.byKey(const Key('trocar-treino')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('troca-1')));
    await settle(tester);
    await tester.tap(find.text('Trocar').last);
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
}
