import 'package:flutter_test/flutter_test.dart';
import 'package:folego/domain/day_sets.dart';
import 'package:folego/domain/models.dart';

void main() {
  const a = Exercise(id: 1, name: 'A', unit: ExerciseUnit.reps);
  const b = Exercise(id: 2, name: 'B', unit: ExerciseUnit.reps);
  const c = Exercise(id: 3, name: 'C', unit: ExerciseUnit.reps);
  SetLog s(int? item, int ex, int n) =>
      SetLog(dayId: 1, planItemId: item, exerciseId: ex, number: n, reps: 10);

  test('séries de itens que saíram da ficha viram extras', () {
    const items = [PlanItem(id: 10, planId: 1, exercise: a)];
    final split = splitDaySets(items, [s(10, 1, 1), s(11, 2, 1), s(null, 3, 1)]);
    expect(split.perItem.single.length, 1);
    expect(split.extras.keys, [2, 3]);
    expect(split.done, 3);
  });

  test('item refeito com o mesmo exercício recupera as séries', () {
    const items = [
      PlanItem(id: 20, planId: 1, exercise: b),
      PlanItem(id: 21, planId: 1, exercise: c, substitutes: [a]),
    ];
    final split = splitDaySets(items, [s(10, 1, 1), s(10, 1, 2)]);
    expect(split.perItem[0], isEmpty);
    expect(split.perItem[1].length, 2);
    expect(split.extras, isEmpty);
    expect(split.done, 1);
  });

  test('exercício trocado no item não some', () {
    const items = [PlanItem(id: 10, planId: 1, exercise: b)];
    final split = splitDaySets(items, [s(10, 1, 1)]);
    expect(split.perItem.single, isEmpty);
    expect(split.extras.keys, [1]);
  });
}
