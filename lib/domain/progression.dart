// Progressão de carga ("dupla progressão"): quando todas as séries planejadas
// batem o teto da faixa de repetições, é hora de subir a carga.
import 'models.dart';

/// Sugestão para a próxima sessão.
class ProgressionAdvice {
  const ProgressionAdvice({required this.message, this.nextLoadKg});

  /// Carga sugerida; `null` quando o exercício é com o peso do corpo.
  final double? nextLoadKg;
  final String message;
}

/// Carga de trabalho da sessão: a menor carga usada nas séries (conservador).
double? workingLoad(List<SetLog> sets) {
  final loads = [
    for (final s in sets)
      if (s.loadKg != null && s.loadKg! > 0) s.loadKg!
  ];
  if (loads.isEmpty) return null;
  return loads.reduce((a, b) => a < b ? a : b);
}

/// Bateu o teto de reps em todas as [plannedSets] séries?
///
/// Sem teto (`repsMax == null`, "perto da falha") nunca dispara.
bool hitTopOfRange(List<SetLog> sets, int plannedSets, int? repsMax) {
  if (repsMax == null || plannedSets <= 0) return false;
  if (sets.length < plannedSets) return false;
  final sorted = [...sets]..sort((a, b) => a.number.compareTo(b.number));
  return sorted.take(plannedSets).every((s) => s.reps >= repsMax);
}

/// Arredonda para o múltiplo de 0,5 kg mais próximo (anilhas e halteres).
double roundLoad(double kg) => (kg * 2).round() / 2;

/// Conselho a partir das séries da última sessão de um exercício.
ProgressionAdvice? progressionAdvice({
  required List<SetLog> lastSets,
  required int plannedSets,
  required int? repsMax,
  required double incrementKg,
  ExerciseUnit unit = ExerciseUnit.reps,
}) {
  if (!hitTopOfRange(lastSets, plannedSets, repsMax)) return null;
  final load = workingLoad(lastSets);
  if (load == null || incrementKg <= 0) {
    return ProgressionAdvice(
      message: unit == ExerciseUnit.seconds
          ? 'Bateu o tempo máximo em todas as séries: aumente o tempo ou '
              'passe para uma variação mais difícil.'
          : 'Bateu o máximo de reps em todas as séries: adicione carga ou '
              'passe para uma variação mais difícil.',
    );
  }
  final next = roundLoad(load + incrementKg);
  return ProgressionAdvice(
    nextLoadKg: next,
    message: 'Bateu $repsMax reps em todas as séries. Suba a carga.',
  );
}
