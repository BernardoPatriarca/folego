import 'package:flutter_test/flutter_test.dart';
import 'package:folego/domain/exercise_images.dart';
import 'package:folego/domain/models.dart';
import 'package:folego/domain/progression.dart';

SetLog s(int n, double reps, [double? kg]) =>
    SetLog(dayId: 1, exerciseId: 1, number: n, reps: reps, loadKg: kg);

void main() {
  group('Progressão de carga', () {
    test('bateu o teto em todas as séries: sugere carga + incremento', () {
      final a = progressionAdvice(
        lastSets: [s(1, 10, 40), s(2, 10, 40), s(3, 11, 40), s(4, 10, 40)],
        plannedSets: 4,
        repsMax: 10,
        incrementKg: 2.5,
      );
      expect(a, isNotNull);
      expect(a!.nextLoadKg, 42.5);
    });

    test('uma série abaixo do teto: sem sugestão', () {
      expect(
          progressionAdvice(
            lastSets: [s(1, 10, 40), s(2, 9, 40), s(3, 10, 40)],
            plannedSets: 3,
            repsMax: 10,
            incrementKg: 2.5,
          ),
          isNull);
    });

    test('faltou série planejada: sem sugestão', () {
      expect(hitTopOfRange([s(1, 12), s(2, 12)], 3, 12), isFalse);
    });

    test('perto da falha (sem teto) nunca sugere', () {
      expect(hitTopOfRange([s(1, 30), s(2, 30)], 2, null), isFalse);
    });

    test('cargas diferentes: parte da menor (conservador)', () {
      final a = progressionAdvice(
        lastSets: [s(1, 12, 20), s(2, 12, 18), s(3, 12, 20)],
        plannedSets: 3,
        repsMax: 12,
        incrementKg: 1,
      );
      expect(a!.nextLoadKg, 19);
    });

    test('peso do corpo: sugere variação mais difícil, sem carga', () {
      final a = progressionAdvice(
        lastSets: [s(1, 15), s(2, 16), s(3, 15)],
        plannedSets: 3,
        repsMax: 15,
        incrementKg: 0,
      );
      expect(a!.nextLoadKg, isNull);
      expect(a.message, contains('variação mais difícil'));
    });

    test('arredonda em 0,5 kg', () {
      expect(roundLoad(21.3), 21.5);
      expect(roundLoad(21.2), 21.0);
    });
  });

  test('chave da imagem sem acentos', () {
    expect(exerciseImageKey('Tríceps na polia'), 'triceps_na_polia');
    expect(exerciseImageKey('Step-up'), 'step_up');
    expect(exerciseImageKey('Elevação de pernas pendurado'),
        'elevacao_de_pernas_pendurado');
  });

  test('prescrição legível', () {
    const e = Exercise(name: 'Afundo búlgaro', unit: ExerciseUnit.reps, group: 'pernas');
    const p = Exercise(name: 'Prancha', unit: ExerciseUnit.seconds);
    expect(const PlanItem(planId: 1, exercise: e, sets: 3, repsMin: 10, repsMax: 10, perSide: true).prescription,
        '3 × 10 por perna');
    expect(const PlanItem(planId: 1, exercise: p, sets: 3, repsMin: 30, repsMax: 60).prescription,
        '3 × 30–60 s');
    expect(const PlanItem(planId: 1, exercise: e, sets: 4).prescription,
        '4 × perto da falha');
  });
}
