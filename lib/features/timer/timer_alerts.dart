// Avisos do cronômetro: notificação agendada (toca mesmo com o app em
// segundo plano), vibração e tela ligada. Tudo local: nada usa internet.
//
// Nos testes, `NoopTimerAlerts` substitui a implementação do aparelho.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:wakelock_plus/wakelock_plus.dart';

abstract class TimerAlerts {
  /// Pede a permissão de notificação (Android 13+). Só pergunta uma vez por
  /// execução do app; recusar não quebra nada, só não há aviso em segundo
  /// plano.
  Future<void> requestPermission();

  /// Agenda o aviso de fim para daqui a [after] (substitui o anterior).
  Future<void> schedule({
    required Duration after,
    required String title,
    required String body,
    required bool sound,
    required bool vibrate,
  });

  /// Cancela o aviso agendado e tira a notificação da barra.
  Future<void> cancel();

  /// Aviso dentro do app, no instante em que o tempo acaba.
  Future<void> ring({required bool sound, required bool vibrate});

  Future<void> keepScreenOn(bool on);
}

class NoopTimerAlerts implements TimerAlerts {
  const NoopTimerAlerts();
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> schedule({
    required Duration after,
    required String title,
    required String body,
    required bool sound,
    required bool vibrate,
  }) async {}
  @override
  Future<void> cancel() async {}
  @override
  Future<void> ring({required bool sound, required bool vibrate}) async {}
  @override
  Future<void> keepScreenOn(bool on) async {}
}

class DeviceTimerAlerts implements TimerAlerts {
  DeviceTimerAlerts();

  static const _id = 7001;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;
  bool _asked = false;
  bool _granted = false;

  Future<bool> _init() => _ready ??= () async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Notificações indisponíveis: $e');
      return false;
    }
  }();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> requestPermission() async {
    if (_asked || !await _init()) return;
    _asked = true;
    try {
      _granted = await _android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('Permissão de notificação: $e');
    }
  }

  /// Canais do Android não mudam depois de criados: um por combinação.
  AndroidNotificationDetails _details(bool sound, bool vibrate) {
    final id = 'cronometro_${sound ? 's' : 'x'}${vibrate ? 'v' : 'x'}';
    return AndroidNotificationDetails(
      id,
      'Cronômetro${sound ? '' : ' (sem som)'}${vibrate ? '' : ' (sem vibrar)'}',
      channelDescription: 'Fim do descanso e do tempo da série.',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      playSound: sound,
      enableVibration: vibrate,
      vibrationPattern: vibrate
          ? Int64List.fromList([0, 400, 200, 400, 200, 600])
          : null,
      onlyAlertOnce: true,
      autoCancel: true,
    );
  }

  @override
  Future<void> schedule({
    required Duration after,
    required String title,
    required String body,
    required bool sound,
    required bool vibrate,
  }) async {
    if (!await _init()) return;
    final at = tz.TZDateTime.from(DateTime.now().add(after), tz.UTC);
    final details = NotificationDetails(android: _details(sound, vibrate));
    try {
      await _plugin.cancel(id: _id);
      try {
        await _plugin.zonedSchedule(
          id: _id,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          title: title,
          body: body,
        );
      } on PlatformException {
        // Sem permissão de alarme exato: aviso aproximado (segundos).
        await _plugin.zonedSchedule(
          id: _id,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
        );
      }
    } catch (e) {
      debugPrint('Falha ao agendar aviso: $e');
    }
  }

  @override
  Future<void> cancel() async {
    if (!await _init()) return;
    try {
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('Falha ao cancelar aviso: $e');
    }
  }

  @override
  Future<void> ring({required bool sound, required bool vibrate}) async {
    // Com a permissão concedida, a notificação agendada já toca e vibra
    // (inclusive com o app aberto); aqui só reforçamos.
    if (vibrate) {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      await HapticFeedback.heavyImpact();
    }
    if (sound && !_granted) {
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  Future<void> keepScreenOn(bool on) async {
    try {
      on ? await WakelockPlus.enable() : await WakelockPlus.disable();
    } catch (e) {
      debugPrint('Wakelock: $e');
    }
  }
}

final timerAlertsProvider = Provider<TimerAlerts>((ref) => DeviceTimerAlerts());
