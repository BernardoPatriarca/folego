// Providers de leitura usados por várias telas. Todos observam a revisão de
// dados, então qualquer escrita (bumpData) recarrega o que estiver na tela.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dates.dart';
import '../domain/golden_rule.dart';
import '../domain/models.dart';
import '../domain/streak.dart';
import '../features/today/workout_repository.dart';
import 'providers.dart';

/// O dia do app só vira às 3h da manhã: um treino que passa da meia-noite
/// continua valendo para o dia em que começou.
const dayTurnHour = 3;

/// "Hoje" sem hora (virando às [dayTurnHour]h). Recalcula a cada revisão (e
/// ao voltar ao app).
final todayProvider = Provider<DateTime>((ref) {
  ref.watch(dataRevisionProvider);
  return dateOnly(ref
      .watch(clockProvider)()
      .subtract(const Duration(hours: dayTurnHour)));
});

final goldenRuleProvider = FutureProvider<GoldenRuleConfig>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(configRepositoryProvider).goldenRule();
});

final weekStartsOnSundayProvider = FutureProvider<bool>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(configRepositoryProvider).weekStartsOnSunday();
});

final cardioWeeklyGoalProvider = FutureProvider<int>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(configRepositoryProvider).cardioWeeklyGoal();
});

final profileProvider = FutureProvider<Profile?>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(configRepositoryProvider).profile();
});

final exercisesProvider = FutureProvider<List<Exercise>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(catalogRepositoryProvider).exercises();
});

final activeExercisesProvider = FutureProvider<List<Exercise>>((ref) async {
  final all = await ref.watch(exercisesProvider.future);
  return all.where((e) => e.active).toList();
});

final measureTypesProvider = FutureProvider<List<MeasureType>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(catalogRepositoryProvider).measureTypes();
});

final dayProvider = FutureProvider.family<WorkoutDay?, DateTime>((ref, date) {
  ref.watch(dataRevisionProvider);
  return ref.watch(workoutRepositoryProvider).day(date);
});

final goalsForDateProvider =
    FutureProvider.family<List<GoalView>, DateTime>((ref, date) {
  ref.watch(dataRevisionProvider);
  return ref.watch(workoutRepositoryProvider).goalsForDate(date);
});

final cardioForDateProvider =
    FutureProvider.family<List<CardioView>, DateTime>((ref, date) {
  ref.watch(dataRevisionProvider);
  return ref.watch(cardioRepositoryProvider).forDate(date);
});

/// Meta sugerida pela regra de ouro para (exercício, dia).
final suggestionProvider =
    FutureProvider.family<int?, (int, DateTime)>((ref, key) async {
  ref.watch(dataRevisionProvider);
  final rule = await ref.watch(goldenRuleProvider.future);
  final repo = ref.watch(catalogRepositoryProvider);
  final exercise = await repo.exercise(key.$1);
  if (exercise == null) return null;
  return ref.watch(workoutRepositoryProvider).suggestion(exercise, key.$2, rule);
});

final streakProvider = FutureProvider<int>((ref) async {
  ref.watch(dataRevisionProvider);
  final days = await ref.watch(workoutRepositoryProvider).activeDays();
  return currentStreak(days, ref.watch(todayProvider));
});

/// Recordes de reps/segundos (metas) e de carga (séries da ficha), do mais
/// recente para o mais antigo.
final recordsProvider = FutureProvider<List<RecordView>>((ref) async {
  ref.watch(dataRevisionProvider);
  final reps = await ref.watch(workoutRepositoryProvider).records();
  final loads = await ref.watch(planRepositoryProvider).loadRecords();
  // Ordenação estável: em datas iguais mantém a ordem de cada lista.
  final all = [...reps, ...loads];
  final index = {for (var i = 0; i < all.length; i++) all[i]: i};
  return all
    ..sort((a, b) {
      final c = b.record.date.compareTo(a.record.date);
      return c != 0 ? c : index[a]!.compareTo(index[b]!);
    });
});

// ---------- Ficha de treino ----------

final plansProvider = FutureProvider<List<WorkoutPlan>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).plans();
});

/// Treino da ficha para o dia da semana de [date].
/// Treino da data: o do dia da semana ou o da troca feita para ela.
final planForDateProvider =
    FutureProvider.family<WorkoutPlan?, DateTime>((ref, date) async {
  final all = await ref.watch(plansProvider.future);
  final weekday =
      await ref.watch(planRepositoryProvider).swapFor(date) ?? date.weekday;
  return all.where((p) => p.weekday == weekday).firstOrNull;
});

final setsForDateProvider =
    FutureProvider.family<List<SetLog>, DateTime>((ref, date) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).setsFor(date);
});

/// Última sessão de (exercício) antes de (data).
final lastSessionProvider =
    FutureProvider.family<SetSession?, (int, DateTime)>((ref, key) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).lastSession(key.$1, key.$2);
});

final assessmentsProvider = FutureProvider<List<BodyAssessment>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bodyRepositoryProvider).assessments();
});

final bodyGoalsProvider = FutureProvider<List<BodyGoal>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bodyRepositoryProvider).goals();
});
