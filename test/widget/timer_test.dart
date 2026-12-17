// Cronômetro: descanso automático depois do ✓ e cronômetro de execução.
import 'package:flutter_test/flutter_test.dart';
import 'package:folego/core/db/ficha_seed.dart';
import 'package:folego/features/timer/timer_alerts.dart';
import 'package:folego/features/timer/workout_timer.dart';
import 'package:folego/features/settings/config_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class FakeAlerts extends NoopTimerAlerts {
  final scheduled = <Duration>[];
  int rings = 0;
  int cancels = 0;
  final screen = <bool>[];

  @override
  Future<void> schedule({
    required Duration after,
    required String title,
    required String body,
    required bool sound,
    required bool vibrate,
  }) async => scheduled.add(after);
  @override
  Future<void> ring({required bool sound, required bool vibrate}) async =>
      rings++;
  @override
  Future<void> cancel() async => cancels++;
  @override
  Future<void> keepScreenOn(bool on) async => screen.add(on);
}

void main() {
  late DateTime now;

  Future<void> openMonday(
    WidgetTester tester,
    FakeAlerts alerts, {
    bool autoRest = true,
  }) async {
    final db = await openWidgetDb();
    await seedFicha(db);
    if (!autoRest) {
      await ConfigRepository(db).set(TimerSettings.keyAutoRest, '0');
    }
    now = DateTime(2026, 11, 23, 9);
    await pumpApp(tester, db, alerts: alerts, now: () => now);
    final ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/treino', extra: DateTime(2026, 11, 23));
    await settle(tester);
  }

  testWidgets('✓ numa série nova começa o descanso da ficha', (tester) async {
    final alerts = FakeAlerts();
    await openMonday(tester, alerts);
    expect(alerts.screen, [true], reason: 'tela fica ligada');

    await tester.enterText(find.byKey(const Key('carga-1')).first, '40');
    await tester.enterText(find.byKey(const Key('reps-1')).first, '10');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(find.text('3:00'), findsOneWidget);
    expect(
      find.text('Próxima: série 2 de 3 · Agachamento goblet'),
      findsOneWidget,
    );
    expect(alerts.scheduled.last, const Duration(seconds: 180));

    await tester.tap(find.text('+15'));
    await settle(tester);
    expect(find.text('3:15'), findsOneWidget);
    expect(alerts.scheduled.last, const Duration(seconds: 195));

    now = now.add(const Duration(seconds: 196));
    await settle(tester);
    expect(find.text('Bora, próxima série!'), findsOneWidget);
    expect(alerts.rings, 1);

    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('Bora, próxima série!'), findsNothing);

    // Editar uma série já lançada não reinicia o descanso.
    await tester.enterText(find.byKey(const Key('reps-1')).first, '11');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.byKey(const Key('descanso-tempo')), findsNothing);
  });

  testWidgets('descanso automático desligado não abre a barra', (tester) async {
    final alerts = FakeAlerts();
    await openMonday(tester, alerts, autoRest: false);
    await tester.enterText(find.byKey(const Key('reps-1')).first, '10');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.byKey(const Key('descanso-tempo')), findsNothing);
    expect(alerts.scheduled, isEmpty);
  });

  testWidgets('cronômetro de execução preenche o tempo e salva', (
    tester,
  ) async {
    final alerts = FakeAlerts();
    final db = await openWidgetDb();
    await seedFicha(db);
    now = DateTime(2026, 11, 23, 9); // segunda: termina com prancha
    await pumpApp(tester, db, alerts: alerts, now: () => now);
    final ctx = tester.element(find.byType(Scaffold).first);
    GoRouter.of(ctx).push('/treino', extra: DateTime(2026, 11, 23));
    await settle(tester);

    final play = find.byKey(const Key('cronometro-1'));
    await tester.dragUntilVisible(
        play, find.byType(ListView).first, const Offset(0, -200));
    await tapVisible(tester, play.first);
    await settle(tester);
    expect(find.byKey(const Key('alvo-segundos')), findsOneWidget);
    await tester.tap(find.text('Começar'));
    await settle(tester);
    now = now.add(const Duration(seconds: 3));
    await settle(tester);
    now = now.add(const Duration(seconds: 70));
    await settle(tester);
    expect(find.text('alvo batido ✓'), findsOneWidget);
    expect(alerts.rings, 1);
    await tester.tap(find.text('Parar'));
    await settle(tester);

    final rows = await db.query('serie');
    expect(rows, hasLength(1));
    expect(rows.first['reps'], 70);
    expect(find.byKey(const Key('descanso-tempo')), findsOneWidget);
  });
}
