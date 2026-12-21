// O que foi feito num dia, independente de como a ficha está hoje.
//
// As séries guardam o exercício feito e o item da ficha de quando foram
// lançadas. Se a ficha muda depois (item removido, exercício trocado ou o dia
// trocado por outro treino), as séries continuam valendo para aquele dia.
import 'models.dart';

/// A série é deste item da ficha (mesmo item e um exercício dele).
bool setBelongsTo(PlanItem item, SetLog s) =>
    item.id != null &&
    s.planItemId == item.id &&
    item.options.any((e) => e.id == s.exerciseId);

/// Séries de um dia repartidas entre os itens da ficha mostrada e os
/// exercícios feitos fora dela.
class DaySets {
  const DaySets(this.perItem, this.extras);

  /// Séries de cada item, na ordem dos itens.
  final List<List<SetLog>> perItem;

  /// Exercícios feitos que não estão na ficha mostrada (id → séries), na
  /// ordem em que aparecem.
  final Map<int, List<SetLog>> extras;

  /// Exercícios feitos no dia.
  int get done => perItem.where((l) => l.isNotEmpty).length + extras.length;
}

DaySets splitDaySets(List<PlanItem> items, List<SetLog> sets) {
  final perItem = [for (final _ in items) <SetLog>[]];
  final extras = <int, List<SetLog>>{};
  for (final s in sets) {
    final k = items.indexWhere((i) => setBelongsTo(i, s));
    if (k >= 0) {
      perItem[k].add(s);
    } else {
      (extras[s.exerciseId] ??= []).add(s);
    }
  }
  // Ficha refeita com o mesmo exercício: as séries voltam para o item novo.
  for (final exId in extras.keys.toList()) {
    final k = [
      for (var i = 0; i < items.length; i++) i,
    ].where((i) => perItem[i].isEmpty).where(
      (i) => items[i].options.any((e) => e.id == exId),
    ).firstOrNull;
    if (k != null) perItem[k] = extras.remove(exId)!;
  }
  return DaySets(perItem, extras);
}
