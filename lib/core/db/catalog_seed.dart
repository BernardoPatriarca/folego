// Exercícios extras do catálogo (schema 5): máquinas, polia, halteres e
// treino em casa. Não entram na ficha; ficam disponíveis em
// "Adicionar exercício/substituto" no editor da ficha, já com pictograma.
import 'package:sqflite/sqflite.dart';

import 'ficha_seed.dart';

/// nome → (unidade, grupo).
const extraExercises = <String, (String, String)>{
  // Máquinas
  'Voador (peck deck)': ('reps', 'peito'),
  'Cadeira adutora': ('reps', 'pernas'),
  'Leg press horizontal': ('reps', 'pernas'),
  'Glúteo na máquina': ('reps', 'glúteos'),
  'Tríceps na máquina': ('reps', 'braços'),
  'Abdominal na máquina': ('reps', 'core'),
  'Puxada articulada': ('reps', 'costas'),
  'Remada articulada': ('reps', 'costas'),
  // Polia
  'Crossover de cima para baixo': ('reps', 'peito'),
  'Pulldown com braços estendidos': ('reps', 'costas'),
  'Remada alta na polia': ('reps', 'ombros'),
  'Elevação frontal na polia': ('reps', 'ombros'),
  'Tríceps unilateral na polia': ('reps', 'braços'),
  'Rosca na polia alta': ('reps', 'braços'),
  'Lenhador na polia': ('reps', 'core'),
  'Pull-through na polia': ('reps', 'glúteos'),
  'Remada baixa unilateral': ('reps', 'costas'),
  // Halteres / peso livre
  'Crucifixo com halteres': ('reps', 'peito'),
  'Supino declinado': ('reps', 'peito'),
  'Pullover com halter': ('reps', 'costas'),
  'Encolhimento com halteres': ('reps', 'costas'),
  'Rosca concentrada': ('reps', 'braços'),
  'Elevação frontal com halteres': ('reps', 'ombros'),
  // Em casa
  'Agachamento com salto': ('reps', 'pernas'),
  'Cadeirinha na parede': ('seg', 'pernas'),
  'Ponte unilateral': ('reps', 'glúteos'),
  'Afundo reverso': ('reps', 'pernas'),
  'Superman': ('reps', 'costas'),
  'Remada invertida na mesa': ('reps', 'costas'),
  'Flexão pike': ('reps', 'ombros'),
  'Flexão arqueiro': ('reps', 'peito'),
  'Canoinha (hollow hold)': ('seg', 'core'),
  'Rosca com elástico': ('reps', 'braços'),
  'Remada com elástico': ('reps', 'costas'),
  'Desenvolvimento com elástico': ('reps', 'ombros'),
};

/// Grava os extras que ainda não existem (pelo nome).
Future<void> seedExtraExercises(DatabaseExecutor db) async {
  for (final e in extraExercises.entries) {
    await ensureExercise(db, e.key, e.value);
  }
}
