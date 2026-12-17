// Ficha de treino semanal de exemplo (schema 3), de uma pessoa fictícia:
// exercícios principais, substitutos em ordem de preferência, séries, faixas
// de repetição e descanso.
//
// Gravada uma única vez: se já houver algum treino na ficha, nada é inserido.
// Exercícios que já existem no catálogo (mesmo nome) são reaproveitados.
import 'package:sqflite/sqflite.dart';

import '../../domain/exercise_images.dart';

/// Exercícios usados pela ficha: nome → (unidade, grupo).
const fichaExercises = <String, (String, String)>{
  // Peito
  'Supino reto': ('reps', 'peito'),
  'Supino com halteres': ('reps', 'peito'),
  'Supino na máquina': ('reps', 'peito'),
  'Flexão com carga': ('reps', 'peito'),
  'Supino inclinado com halteres': ('reps', 'peito'),
  'Supino inclinado com barra': ('reps', 'peito'),
  'Supino inclinado na máquina': ('reps', 'peito'),
  'Crossover de baixo para cima': ('reps', 'peito'),
  'Flexão': ('reps', 'peito'),
  'Flexão inclinada ou de joelhos': ('reps', 'peito'),
  'Flexão declinada': ('reps', 'peito'),
  // Ombros
  'Desenvolvimento': ('reps', 'ombros'),
  'Desenvolvimento com halteres': ('reps', 'ombros'),
  'Desenvolvimento na máquina': ('reps', 'ombros'),
  'Arnold press': ('reps', 'ombros'),
  'Elevação lateral': ('reps', 'ombros'),
  'Elevação lateral na polia': ('reps', 'ombros'),
  'Elevação lateral na máquina': ('reps', 'ombros'),
  'Face pull': ('reps', 'ombros'),
  'Crucifixo invertido com halteres': ('reps', 'ombros'),
  'Voador invertido': ('reps', 'ombros'),
  // Braços
  'Tríceps na polia': ('reps', 'braços'),
  'Tríceps corda': ('reps', 'braços'),
  'Tríceps banco': ('reps', 'braços'),
  'Paralelas': ('reps', 'braços'),
  'Tríceps francês': ('reps', 'braços'),
  'Tríceps testa': ('reps', 'braços'),
  'Tríceps na polia acima da cabeça': ('reps', 'braços'),
  'Coice com halter': ('reps', 'braços'),
  'Rosca direta': ('reps', 'braços'),
  'Rosca com halteres': ('reps', 'braços'),
  'Rosca na polia': ('reps', 'braços'),
  'Rosca Scott': ('reps', 'braços'),
  'Rosca martelo': ('reps', 'braços'),
  'Rosca martelo na corda': ('reps', 'braços'),
  'Rosca inversa': ('reps', 'braços'),
  // Costas
  'Puxada na frente': ('reps', 'costas'),
  'Barra fixa': ('reps', 'costas'),
  'Barra fixa assistida': ('reps', 'costas'),
  'Puxada pegada neutra': ('reps', 'costas'),
  'Remada curvada': ('reps', 'costas'),
  'Remada cavalinho': ('reps', 'costas'),
  'Remada unilateral com halter': ('reps', 'costas'),
  'Remada na máquina': ('reps', 'costas'),
  'Remada baixa no triângulo': ('reps', 'costas'),
  'Remada serrote': ('reps', 'costas'),
  // Pernas
  'Agachamento livre': ('reps', 'pernas'),
  'Agachamento no Smith': ('reps', 'pernas'),
  'Hack squat': ('reps', 'pernas'),
  'Agachamento goblet': ('reps', 'pernas'),
  'Leg press': ('reps', 'pernas'),
  'Agachamento sumô com halter': ('reps', 'pernas'),
  'Cadeira extensora': ('reps', 'pernas'),
  'Agachamento sissy': ('reps', 'pernas'),
  'Step-up': ('reps', 'pernas'),
  'Afundo búlgaro': ('reps', 'pernas'),
  'Afundo andando': ('reps', 'pernas'),
  'Leg press unilateral': ('reps', 'pernas'),
  'Levantamento terra romeno': ('reps', 'pernas'),
  'Stiff com halteres': ('reps', 'pernas'),
  'Good morning': ('reps', 'pernas'),
  'Hiperextensão com carga': ('reps', 'pernas'),
  'Mesa flexora': ('reps', 'pernas'),
  'Cadeira flexora': ('reps', 'pernas'),
  'Flexora em pé': ('reps', 'pernas'),
  'Nordic curl': ('reps', 'pernas'),
  // Glúteos
  'Hip thrust': ('reps', 'glúteos'),
  'Glute bridge': ('reps', 'glúteos'),
  'Hip thrust na máquina': ('reps', 'glúteos'),
  'Coice na polia': ('reps', 'glúteos'),
  'Cadeira abdutora': ('reps', 'glúteos'),
  'Abdução na polia': ('reps', 'glúteos'),
  'Caminhada lateral com elástico': ('reps', 'glúteos'),
  // Panturrilha
  'Panturrilha em pé': ('reps', 'panturrilha'),
  'Panturrilha no leg press': ('reps', 'panturrilha'),
  'Panturrilha no Smith': ('reps', 'panturrilha'),
  'Panturrilha unilateral no degrau': ('reps', 'panturrilha'),
  'Panturrilha sentado': ('reps', 'panturrilha'),
  // Core
  'Prancha': ('seg', 'core'),
  'Prancha lateral': ('seg', 'core'),
  'Dead bug': ('reps', 'core'),
  'Abdominal crunch': ('reps', 'core'),
  'Abdominal na polia': ('reps', 'core'),
  'Abdominal bicicleta': ('reps', 'core'),
  'Elevação de pernas': ('reps', 'core'),
  'Elevação de pernas pendurado': ('reps', 'core'),
  'Abdominal canivete': ('reps', 'core'),
  'Russian twist': ('reps', 'core'),
  'Escalador': ('reps', 'core'),
  'Prancha com toque no ombro': ('reps', 'core'),
};

/// Um exercício da ficha. `repsMax == null` = "perto da falha".
class _Item {
  const _Item(this.name, this.sets, this.repsMin, this.repsMax, this.subs,
      {this.rest = 150, this.inc = 2.5, this.perSide = false, this.note});

  final String name;
  final int sets;
  final int? repsMin;
  final int? repsMax;
  final List<String> subs;
  final int rest;
  final double inc;
  final bool perSide;
  final String? note;
}

class _Day {
  const _Day(this.weekday, this.name, this.type, this.items,
      {this.cardioMin, this.cardioMax, this.note});

  final int weekday;
  final String name;
  final String type;
  final List<_Item> items;
  final int? cardioMin;
  final int? cardioMax;
  final String? note;
}

/// 5º exercício dos dias de cardio + core (schema 4). Só a migração usa:
/// completa fichas antigas que tinham 4 exercícios nesses dias.
const _coreFifth = _Item(
  'Russian twist',
  3,
  16,
  20,
  ['Escalador', 'Prancha com toque no ombro'],
  rest: 90,
  inc: 0,
  note: 'Reps somando os dois lados.',
);

/// Observação da segunda nas fichas antigas (schema 5 troca a antiga por
/// esta). Só a migração usa.
const mondayNote = 'Descanso: 4 min no 1º exercício, 2,5 min nos demais.';
const oldMondayNote = 'Descanso: 2–3 min no 1º exercício, 60–90 s nos demais.';

// Ficha de exemplo (pessoa fictícia): corpo todo 3x por semana, cardio +
// core em dois dias e fim de semana livre.

const _cardioCore = [
  _Item(
    'Dead bug',
    3,
    10,
    12,
    ['Prancha', 'Elevação de pernas'],
    rest: 60,
    inc: 0,
  ),
  _Item(
    'Abdominal bicicleta',
    3,
    16,
    20,
    ['Abdominal crunch', 'Russian twist'],
    rest: 60,
    inc: 0,
    note: 'Reps somando os dois lados.',
  ),
  _Item(
    'Prancha lateral',
    3,
    20,
    40,
    ['Prancha', 'Prancha com toque no ombro'],
    rest: 60,
    inc: 0,
    perSide: true,
  ),
  _Item(
    'Escalador',
    3,
    20,
    30,
    ['Abdominal canivete', 'Elevação de pernas'],
    rest: 60,
    inc: 0,
  ),
  _Item(
    'Flexão inclinada ou de joelhos',
    3,
    null,
    null,
    ['Flexão', 'Flexão declinada'],
    rest: 90,
    inc: 0,
    note: 'Perto da falha.',
  ),
];

const _cardioNote =
    'Cardio leve a moderado 30–40 min: caminhada inclinada, '
    'bike ou elíptico.';

const fichaDays = <_Day>[
  _Day(1, 'Corpo todo A', 'musculacao', [
    _Item(
      'Agachamento goblet',
      3,
      10,
      12,
      ['Leg press', 'Agachamento no Smith'],
      rest: 180,
      inc: 2,
    ),
    _Item(
      'Supino com halteres',
      3,
      8,
      12,
      ['Supino na máquina', 'Flexão com carga'],
      rest: 120,
      inc: 2,
    ),
    _Item(
      'Remada unilateral com halter',
      3,
      10,
      12,
      ['Remada na máquina', 'Remada serrote'],
      rest: 120,
      inc: 2,
      perSide: true,
    ),
    _Item(
      'Elevação lateral',
      3,
      12,
      15,
      ['Elevação lateral na polia', 'Elevação lateral na máquina'],
      rest: 90,
      inc: 1,
    ),
    _Item(
      'Prancha',
      3,
      30,
      45,
      ['Prancha lateral', 'Dead bug'],
      rest: 60,
      inc: 0,
    ),
  ], note: 'Descanso: 3 min no 1º exercício, 1,5–2 min nos demais.'),
  _Day(
    2,
    'Cardio + core',
    'cardio_core',
    _cardioCore,
    cardioMin: 30,
    cardioMax: 40,
    note: _cardioNote,
  ),
  _Day(3, 'Corpo todo B', 'musculacao', [
    _Item(
      'Levantamento terra romeno',
      3,
      8,
      10,
      ['Stiff com halteres', 'Good morning'],
      rest: 180,
      inc: 5,
    ),
    _Item(
      'Desenvolvimento com halteres',
      3,
      8,
      12,
      ['Desenvolvimento na máquina', 'Arnold press'],
      rest: 120,
      inc: 2,
    ),
    _Item('Puxada na frente', 3, 10, 12, [
      'Puxada pegada neutra',
      'Barra fixa assistida',
    ], rest: 120),
    _Item(
      'Afundo andando',
      3,
      10,
      10,
      ['Afundo búlgaro', 'Step-up'],
      rest: 120,
      inc: 2,
      perSide: true,
    ),
    _Item(
      'Rosca martelo',
      3,
      10,
      12,
      ['Rosca martelo na corda', 'Rosca com halteres'],
      rest: 90,
      inc: 1,
    ),
  ]),
  _Day(
    4,
    'Cardio + core',
    'cardio_core',
    _cardioCore,
    cardioMin: 30,
    cardioMax: 40,
    note: _cardioNote,
  ),
  _Day(5, 'Corpo todo C', 'musculacao', [
    _Item(
      'Hip thrust',
      4,
      8,
      12,
      ['Glute bridge', 'Hip thrust na máquina'],
      rest: 180,
      inc: 5,
    ),
    _Item('Supino inclinado na máquina', 3, 10, 12, [
      'Supino inclinado com halteres',
      'Crossover de baixo para cima',
    ], rest: 120),
    _Item('Remada baixa no triângulo', 3, 10, 12, [
      'Remada cavalinho',
      'Remada na máquina',
    ], rest: 120),
    _Item('Cadeira flexora', 3, 12, 15, [
      'Mesa flexora',
      'Flexora em pé',
    ], rest: 90),
    _Item(
      'Tríceps corda',
      3,
      12,
      15,
      ['Tríceps na polia', 'Tríceps banco'],
      rest: 90,
      inc: 1,
    ),
  ]),
  _Day(6, 'Descanso', 'descanso', []),
  _Day(7, 'Descanso', 'descanso', []),
];

/// Grava a ficha se ainda não existir nenhum treino.
Future<void> seedFicha(DatabaseExecutor db) async {
  final existing = await db.rawQuery('SELECT COUNT(*) AS n FROM ficha_treino');
  if (((existing.first['n'] as num?) ?? 0) > 0) return;

  final ids = <String, int>{};
  Future<int> exerciseId(String name) async =>
      ids[name] ??= await _ensureExercise(db, name);

  for (final day in fichaDays) {
    final planId = await db.insert('ficha_treino', {
      'dia_semana': day.weekday,
      'nome': day.name,
      'tipo': day.type,
      'cardio_min_min': day.cardioMin,
      'cardio_min_max': day.cardioMax,
      'observacao': day.note,
    });
    for (var i = 0; i < day.items.length; i++) {
      final it = day.items[i];
      await _insertItem(db, planId, i, it, exerciseId);
    }
  }
}

Future<void> _insertItem(DatabaseExecutor db, int planId, int order, _Item it,
    Future<int> Function(String) exerciseId) async {
  final itemId = await db.insert('ficha_exercicio', {
    'ficha_treino_id': planId,
    'exercicio_id': await exerciseId(it.name),
    'ordem': order,
    'series': it.sets,
    'reps_min': it.repsMin,
    'reps_max': it.repsMax,
    'por_lado': it.perSide ? 1 : 0,
    'descanso_seg': it.rest,
    'incremento_kg': it.inc,
    'observacao': it.note,
  });
  for (var j = 0; j < it.subs.length; j++) {
    await db.insert('ficha_substituto', {
      'ficha_exercicio_id': itemId,
      'exercicio_id': await exerciseId(it.subs[j]),
      'ordem': j,
    });
  }
}

/// Id do exercício pelo nome, criando-o (fora das metas diárias) se faltar.
Future<int> _ensureExercise(DatabaseExecutor db, String name) =>
    ensureExercise(db, name, fichaExercises[name]);

/// Id do exercício pelo nome; cria (fora das metas diárias, com pictograma)
/// se não existir. [info] = (unidade, grupo).
Future<int> ensureExercise(
    DatabaseExecutor db, String name, (String, String)? info) async {
  final (unit, group) = info ?? ('reps', null);
  final rows = await db.query('exercicio',
      columns: ['id', 'imagem'],
      where: 'nome = ? COLLATE NOCASE',
      whereArgs: [name]);
  if (rows.isNotEmpty) {
    final id = rows.first['id'] as int;
    if (rows.first['imagem'] == null) {
      await db.update('exercicio', {'imagem': exerciseImageKey(name)},
          where: 'id = ?', whereArgs: [id]);
    }
    return id;
  }
  final maxOrder = await db.rawQuery('SELECT MAX(ordem) AS m FROM exercicio');
  // Entram desativados: "ativo" controla as metas diárias (regra de ouro)
  // e a aba Lançar; na ficha eles aparecem de qualquer jeito.
  return db.insert('exercicio', {
    'nome': name,
    'unidade': unit,
    'grupo': group,
    'ativo': 0,
    'ordem': ((maxOrder.first['m'] as num?) ?? 0).toInt() + 1,
    'imagem': exerciseImageKey(name),
  });
}

/// Schema 4: dias de cardio + core ganham um 5º exercício (meta de 5 por
/// dia). Só mexe em fichas que já existem e ainda não têm o exercício.
Future<void> addCoreFifthExercise(DatabaseExecutor db) async {
  final days = await db.query('ficha_treino',
      columns: ['id'], where: "tipo = 'cardio_core'");
  for (final d in days) {
    final planId = d['id'] as int;
    final items = await db.rawQuery('''
SELECT e.nome, f.ordem FROM ficha_exercicio f
JOIN exercicio e ON e.id = f.exercicio_id WHERE f.ficha_treino_id = ?''',
        [planId]);
    if (items.length >= 5 ||
        items.any((r) => r['nome'] == _coreFifth.name)) {
      continue;
    }
    final next = items.fold<int>(
        -1, (m, r) => (r['ordem'] as int) > m ? r['ordem'] as int : m) + 1;
    await _insertItem(
        db, planId, next, _coreFifth, (n) => _ensureExercise(db, n));
  }
}

/// Schema 5: descansos padrão dobrados (pedido do dono: "tem que ter
/// bastante descanso"). Só altera os valores que ainda são os padrões antigos;
/// tempos ajustados à mão ficam como estão.
const restDoubling = {150: 240, 75: 150, 60: 120, 45: 90};

Future<void> doubleDefaultRests(DatabaseExecutor db) async {
  await db.update('ficha_treino', {'observacao': mondayNote},
      where: 'observacao = ?', whereArgs: [oldMondayNote]);
  // Uma passada com CASE para não encadear (75 → 150 → 240).
  final cases = restDoubling.entries
      .map((e) => 'WHEN ${e.key} THEN ${e.value}')
      .join(' ');
  await db.rawUpdate('UPDATE ficha_exercicio SET descanso_seg = '
      'CASE descanso_seg $cases END '
      'WHERE descanso_seg IN (${restDoubling.keys.join(', ')})');
}
