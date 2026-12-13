// Estado do cronômetro de descanso. Baseado no horário de término (não em
// contagem de ticks), então continua certo com a tela apagada ou o app em
// segundo plano.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'timer_alerts.dart';

/// Configurações do cronômetro (Mais › Cronômetro). Tudo ligado por padrão.
class TimerSettings {
  const TimerSettings({
    this.autoRest = true,
    this.sound = true,
    this.vibrate = true,
  });

  final bool autoRest;
  final bool sound;
  final bool vibrate;

  static const keyAutoRest = 'timer_auto_descanso';
  static const keySound = 'timer_som';
  static const keyVibrate = 'timer_vibrar';
}

final timerSettingsProvider = FutureProvider<TimerSettings>((ref) async {
  ref.watch(dataRevisionProvider);
  final config = ref.watch(configRepositoryProvider);
  Future<bool> on(String k) async => (await config.get(k)) != '0';
  return TimerSettings(
    autoRest: await on(TimerSettings.keyAutoRest),
    sound: await on(TimerSettings.keySound),
    vibrate: await on(TimerSettings.keyVibrate),
  );
});

class RestState {
  const RestState({
    required this.endAt,
    required this.total,
    required this.next,
    this.rung = false,
  });

  final DateTime endAt;
  final Duration total;

  /// "Próxima: série 3 de 4 · Supino reto".
  final String next;

  /// Já avisou o fim (evita vibrar de novo a cada tick).
  final bool rung;

  Duration remaining(DateTime now) => endAt.difference(now);

  RestState copyWith({DateTime? endAt, Duration? total, bool? rung}) =>
      RestState(
        endAt: endAt ?? this.endAt,
        total: total ?? this.total,
        next: next,
        rung: rung ?? this.rung,
      );
}

class RestTimer extends Notifier<RestState?> {
  @override
  RestState? build() => null;

  DateTime get _now => ref.read(clockProvider)();
  TimerAlerts get _alerts => ref.read(timerAlertsProvider);

  /// O descanso acabou e o aviso de fim já foi dado.
  bool get finished => state?.rung ?? false;

  Future<TimerSettings> _settings() async {
    try {
      return await ref.read(timerSettingsProvider.future);
    } catch (_) {
      return const TimerSettings();
    }
  }

  /// Começa (ou recomeça) o descanso de [seconds].
  Future<void> start(int seconds, {required String next}) async {
    final total = Duration(seconds: seconds);
    state = RestState(endAt: _now.add(total), total: total, next: next);
    await _schedule();
  }

  /// Ajusta o tempo restante (±15 s). Nunca abaixo de zero.
  Future<void> adjust(int deltaSec) async {
    final s = state;
    if (s == null) return;
    var end = s.endAt.add(Duration(seconds: deltaSec));
    if (end.isBefore(_now)) end = _now;
    var total = s.total + Duration(seconds: deltaSec);
    if (total < Duration.zero) total = Duration.zero;
    state = s.copyWith(endAt: end, total: total, rung: false);
    await _schedule();
  }

  /// Pula o descanso ou fecha o aviso de fim.
  Future<void> stop() async {
    state = null;
    await _alerts.cancel();
  }

  /// Chamado pela barra a cada tick: avisa uma vez quando o tempo acaba.
  Future<void> tick() async {
    final s = state;
    if (s == null || s.rung || s.remaining(_now) > Duration.zero) return;
    state = s.copyWith(rung: true);
    final cfg = await _settings();
    await _alerts.ring(sound: cfg.sound, vibrate: cfg.vibrate);
  }

  Future<void> _schedule() async {
    final s = state;
    if (s == null) return;
    final left = s.remaining(_now);
    if (left <= Duration.zero) {
      await _alerts.cancel();
      return;
    }
    final cfg = await _settings();
    await _alerts.schedule(
      after: left,
      title: 'Descanso acabou',
      body: 'Bora, próxima série! ${s.next}',
      sound: cfg.sound,
      vibrate: cfg.vibrate,
    );
  }
}

final restTimerProvider = NotifierProvider<RestTimer, RestState?>(
  RestTimer.new,
);
