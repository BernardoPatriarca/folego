// Barra de descanso (fixa no rodapé do treino) e cronômetro de execução
// para exercícios por tempo (prancha, cadeirinha...).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';
import '../../core/widgets/common.dart';
import 'timer_alerts.dart';
import 'workout_timer.dart';

String fmtClock(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Rodapé em brasa: "Descanso 1:12 [−15] [+15] [Pular]".
class RestBar extends ConsumerStatefulWidget {
  const RestBar({super.key});

  @override
  ConsumerState<RestBar> createState() => _RestBarState();
}

class _RestBarState extends ConsumerState<RestBar> {
  Timer? _ticker;

  void _sync(RestState? s) {
    final running = s != null && !s.rung;
    if (running && _ticker == null) {
      _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        ref.read(restTimerProvider.notifier).tick();
        setState(() {});
      });
    } else if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(restTimerProvider);
    _sync(s);
    if (s == null) return const SizedBox.shrink();
    final now = ref.watch(clockProvider)();
    final left = s.remaining(now);
    final done = s.rung || left <= Duration.zero;
    final notifier = ref.read(restTimerProvider.notifier);
    final progress = s.total.inMilliseconds <= 0
        ? 1.0
        : 1 - left.inMilliseconds / s.total.inMilliseconds;
    // Terminou: vira um aviso em ar ("Bora, próxima série!"). Correndo: brasa.
    final fg = done ? FolegoColors.onAccent : FolegoColors.ember;

    Widget small(String label, VoidCallback onTap, {String? semantics}) =>
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              backgroundColor: FolegoColors.ember.withValues(alpha: 0.15),
              foregroundColor: FolegoColors.ember,
              minimumSize: const Size(44, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(
                fontFamily: bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFeatures: tabular,
              ),
            ),
            child: Text(label, semanticsLabel: semantics),
          ),
        );

    Widget solid(
      String label,
      VoidCallback onTap,
      Color bg, {
      Color fg = FolegoColors.onAccent,
    }) => Padding(
      padding: const EdgeInsets.only(left: 6),
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(label),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: done ? FolegoColors.accent : FolegoColors.emberSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done
                  ? FolegoColors.accent
                  : FolegoColors.ember.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: done
                        ? Text(
                            'Bora, próxima série!',
                            style: numberStyle(22, color: fg),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Descanso',
                                style: TextStyle(
                                  fontFamily: bodyFont,
                                  color: FolegoColors.ember,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  fmtClock(left),
                                  key: const Key('descanso-tempo'),
                                  style: numberStyle(30, color: fg),
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: progress.clamp(0.0, 1.0),
                                  minHeight: 4,
                                  color: FolegoColors.ember,
                                  backgroundColor: FolegoColors.ember
                                      .withValues(alpha: 0.2),
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (done)
                    solid(
                      'OK',
                      notifier.stop,
                      FolegoColors.background,
                      fg: FolegoColors.text,
                    )
                  else
                    // Em telas estreitas os botões encolhem em vez de vazar.
                    Flexible(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            small(
                              '−15',
                              () => notifier.adjust(-15),
                              semantics: 'Menos 15 segundos',
                            ),
                            small(
                              '+15',
                              () => notifier.adjust(15),
                              semantics: 'Mais 15 segundos',
                            ),
                            solid('Pular', notifier.stop, FolegoColors.ember),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                s.next,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: bodyFont,
                  color: done
                      ? FolegoColors.onAccent
                      : FolegoColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mantém a tela ligada enquanto [child] estiver aberto e pede (uma vez) a
/// permissão de notificação.
class KeepAwake extends ConsumerStatefulWidget {
  const KeepAwake({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends ConsumerState<KeepAwake> {
  late final TimerAlerts _alerts;
  late final RestTimer _rest;

  @override
  void initState() {
    super.initState();
    _alerts = ref.read(timerAlertsProvider);
    _rest = ref.read(restTimerProvider.notifier);
    _alerts.keepScreenOn(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _alerts.requestPermission();
    });
  }

  @override
  void dispose() {
    _alerts.keepScreenOn(false);
    // Saiu do treino com o descanso já terminado: fecha o aviso. Um descanso
    // em andamento continua (e avisa por notificação).
    if (_rest.finished) Future.microtask(_rest.stop);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Abre o cronômetro de execução. Devolve os segundos feitos (ou null se
/// cancelado).
Future<int?> showExecutionTimer(
  BuildContext context, {
  required String title,
  required int targetSec,
}) => Navigator.of(context).push<int>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => ExecutionTimerPage(title: title, targetSec: targetSec),
  ),
);

enum _Phase { setup, countdown, running }

class ExecutionTimerPage extends ConsumerStatefulWidget {
  const ExecutionTimerPage({
    super.key,
    required this.title,
    required this.targetSec,
  });
  final String title;
  final int targetSec;

  @override
  ConsumerState<ExecutionTimerPage> createState() => _ExecutionTimerState();
}

class _ExecutionTimerState extends ConsumerState<ExecutionTimerPage> {
  late int _target = widget.targetSec.clamp(5, 3600);
  _Phase _phase = _Phase.setup;
  DateTime? _countdownStart;
  DateTime? _start;
  bool _rung = false;
  Timer? _ticker;
  late final TimerAlerts _alerts;

  DateTime get _now => ref.read(clockProvider)();

  @override
  void initState() {
    super.initState();
    _alerts = ref.read(timerAlertsProvider);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _alerts.cancel();
    super.dispose();
  }

  Future<TimerSettings> _settings() async {
    try {
      return await ref.read(timerSettingsProvider.future);
    } catch (_) {
      return const TimerSettings();
    }
  }

  void _begin() {
    // O descanso em andamento não faz sentido durante a série.
    ref.read(restTimerProvider.notifier).stop();
    setState(() {
      _phase = _Phase.countdown;
      _countdownStart = _now;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  Future<void> _tick() async {
    if (!mounted) return;
    final now = _now;
    if (_phase == _Phase.countdown &&
        now.difference(_countdownStart!) >= const Duration(seconds: 3)) {
      _phase = _Phase.running;
      _start = now;
      final cfg = await _settings();
      await _alerts.schedule(
        after: Duration(seconds: _target),
        title: 'Tempo batido!',
        body: '${widget.title}: $_target s. Pode parar.',
        sound: cfg.sound,
        vibrate: cfg.vibrate,
      );
    }
    if (_phase == _Phase.running && !_rung && _elapsed >= _target) {
      _rung = true;
      final cfg = await _settings();
      await _alerts.ring(sound: cfg.sound, vibrate: cfg.vibrate);
    }
    if (mounted) setState(() {});
  }

  int get _elapsed => _start == null ? 0 : _now.difference(_start!).inSeconds;

  void _stop() {
    _ticker?.cancel();
    final secs = _elapsed;
    Navigator.of(context).pop(secs > 0 ? secs : null);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: screenAppBar(title: widget.title),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: switch (_phase) {
            _Phase.setup => _setup(t),
            _Phase.countdown => Center(
              child: Text(
                '${3 - _now.difference(_countdownStart!).inSeconds.clamp(0, 2)}',
                style: numberStyle(120, color: FolegoColors.accent),
              ),
            ),
            _Phase.running => _running(t),
          },
        ),
      ),
    );
  }

  Widget _setup(TextTheme t) {
    Widget adj(String label, int delta) => FilledButton.tonal(
      style: FilledButton.styleFrom(
        backgroundColor: FolegoColors.surfaceHigh,
        foregroundColor: FolegoColors.text,
        minimumSize: const Size(64, 48),
      ),
      onPressed: () =>
          setState(() => _target = (_target + delta).clamp(5, 3600)),
      child: Text(label),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Alvo da série',
          textAlign: TextAlign.center,
          style: t.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '$_target s',
          key: const Key('alvo-segundos'),
          textAlign: TextAlign.center,
          style: numberStyle(64, color: FolegoColors.accent),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [adj('−5s', -5), adj('+5s', 5), adj('+15s', 15)],
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: const Text('Começar'),
          onPressed: _begin,
        ),
        const SizedBox(height: 8),
        Text(
          'Conta 3, 2, 1 e começa. Ao bater o alvo, vibra e apita; '
          'dá para continuar e parar quando quiser.',
          textAlign: TextAlign.center,
          style: t.bodySmall,
        ),
      ],
    );
  }

  Widget _running(TextTheme t) {
    final e = _elapsed;
    final hit = e >= _target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: _target == 0 ? 1 : e / _target,
                  // Brasa nos últimos 3 s antes do alvo.
                  ending: !hit && _target - e <= 3,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$e',
                        key: const Key('execucao-segundos'),
                        style: numberStyle(
                          88,
                          color: hit ? FolegoColors.accent : FolegoColors.text,
                        ),
                      ),
                      Text(
                        hit ? 'alvo batido ✓' : 'de $_target s',
                        style: t.titleMedium?.copyWith(
                          color: hit
                              ? FolegoColors.accent
                              : FolegoColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.stop),
          label: const Text('Parar'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          onPressed: _stop,
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.ending});
  final double progress;
  final bool ending;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final base = Paint()
      ..color = FolegoColors.surfaceHighest
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base);
    final fg = Paint()
      ..color = ending ? FolegoColors.ember : FolegoColors.accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.ending != ending;
}

/// Mais › Cronômetro: descanso automático, som e vibração.
class TimerSettingsPage extends ConsumerWidget {
  const TimerSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(timerSettingsProvider).value;
    Future<void> set(String key, bool v) async {
      await ref.read(configRepositoryProvider).set(key, v ? '1' : '0');
      ref.bumpData();
    }

    return Scaffold(
      appBar: screenAppBar(title: 'Cronômetro'),
      body: SafeArea(
        child: s == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  SwitchListTile(
                    key: const Key('timer-auto'),
                    title: const Text('Descanso automático'),
                    subtitle: const Text(
                      'Começa ao tocar no ✓ de uma série nova, com o '
                      'descanso definido na ficha.',
                    ),
                    value: s.autoRest,
                    onChanged: (v) => set(TimerSettings.keyAutoRest, v),
                  ),
                  SwitchListTile(
                    title: const Text('Som'),
                    subtitle: const Text(
                      'Apita no fim do descanso e ao bater '
                      'o tempo da série.',
                    ),
                    value: s.sound,
                    onChanged: (v) => set(TimerSettings.keySound, v),
                  ),
                  SwitchListTile(
                    title: const Text('Vibração'),
                    value: s.vibrate,
                    onChanged: (v) => set(TimerSettings.keyVibrate, v),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'O aviso chega mesmo com o app em segundo plano ou a '
                      'tela bloqueada, se a permissão de notificações estiver '
                      'liberada. Com a tela do treino aberta, o celular não '
                      'apaga a tela. O descanso de cada exercício é editado '
                      'na Ficha de treino.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
