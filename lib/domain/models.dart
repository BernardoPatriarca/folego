// Modelos de domínio do Fôlego. Classes imutáveis, sem dependência de Flutter.
//
// Os nomes das colunas do banco (em português) aparecem só no `toMap`/`fromMap`.

/// Unidade de medida de um exercício.
enum ExerciseUnit {
  reps('reps'),
  seconds('seg');

  const ExerciseUnit(this.db);
  final String db;

  static ExerciseUnit fromDb(String v) =>
      v == 'seg' ? ExerciseUnit.seconds : ExerciseUnit.reps;

  /// Rótulo curto usado depois do número (ex.: "30 reps", "45 s").
  String get short => this == ExerciseUnit.reps ? 'reps' : 's';
}

class Profile {
  const Profile({
    required this.name,
    this.birthDate,
    this.sex,
    this.heightCm,
  });

  final String name;
  final DateTime? birthDate;

  /// 'M' ou 'F'.
  final String? sex;
  final double? heightCm;

  Profile copyWith({
    String? name,
    DateTime? birthDate,
    String? sex,
    double? heightCm,
  }) =>
      Profile(
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
        sex: sex ?? this.sex,
        heightCm: heightCm ?? this.heightCm,
      );
}

class Exercise {
  const Exercise({
    this.id,
    required this.name,
    required this.unit,
    this.group,
    this.active = true,
    this.order = 0,
    this.image,
  });

  final int? id;
  final String name;
  final ExerciseUnit unit;
  final String? group;
  final bool active;
  final int order;

  /// Chave da ilustração em `assets/exercises/` (ver `exercise_images.dart`).
  final String? image;

  Exercise copyWith({
    String? name,
    ExerciseUnit? unit,
    String? group,
    bool? active,
    int? order,
  }) =>
      Exercise(
        id: id,
        name: name ?? this.name,
        unit: unit ?? this.unit,
        group: group ?? this.group,
        active: active ?? this.active,
        order: order ?? this.order,
        image: image,
      );
}

class WorkoutDay {
  const WorkoutDay({
    this.id,
    required this.date,
    this.rest = false,
    this.note,
  });

  final int? id;
  final DateTime date;
  final bool rest;
  final String? note;
}

/// Meta de um exercício num dia (tabela `meta`).
class Goal {
  const Goal({
    this.id,
    required this.dayId,
    required this.exerciseId,
    required this.target,
    this.sets,
    this.done,
    this.effort,
    this.bold = false,
  });

  final int? id;
  final int dayId;
  final int exerciseId;

  /// Alvo do dia (reps ou segundos).
  final double target;
  final int? sets;

  /// Realizado; `null` = ainda não lançado.
  final double? done;

  /// Esforço percebido 1–10.
  final int? effort;

  /// Meta "ousada" (acima da sugestão da regra de ouro).
  final bool bold;

  bool get isLogged => done != null;
}

/// Meta com dados do exercício e da data, para as telas.
class GoalView {
  const GoalView({required this.goal, required this.exercise, required this.date});

  final Goal goal;
  final Exercise exercise;
  final DateTime date;
}

class CardioSession {
  const CardioSession({
    this.id,
    required this.dayId,
    required this.type,
    required this.durationMin,
    this.kcal,
    this.avgHr,
    this.maxHr,
    this.distanceKm,
    this.steps,
    this.note,
  });

  final int? id;
  final int dayId;
  final String type;
  final double durationMin;
  final double? kcal;
  final int? avgHr;
  final int? maxHr;
  final double? distanceKm;
  final int? steps;
  final String? note;
}

/// Sessão de cardio com a data do dia.
class CardioView {
  const CardioView({required this.session, required this.date});
  final CardioSession session;
  final DateTime date;
}

const cardioTypes = [
  'corrida',
  'caminhada',
  'bike',
  'elíptico',
  'escada',
  'pular corda',
  'natação',
  'outro',
];

class PersonalRecord {
  const PersonalRecord({
    this.id,
    required this.exerciseId,
    required this.value,
    required this.date,
    this.goalId,
  });

  final int? id;
  final int exerciseId;
  final double value;
  final DateTime date;
  final int? goalId;
}

enum MeasureCategory {
  circumference('circunferencia', 'Circunferências'),
  skinfold('dobra', 'Dobras cutâneas'),
  other('outro', 'Outras medidas');

  const MeasureCategory(this.db, this.label);
  final String db;
  final String label;

  static MeasureCategory fromDb(String v) =>
      MeasureCategory.values.firstWhere((c) => c.db == v,
          orElse: () => MeasureCategory.other);
}

class MeasureType {
  const MeasureType({
    this.id,
    required this.name,
    required this.unit,
    required this.category,
    this.active = true,
    this.order = 0,
  });

  final int? id;
  final String name;
  final String unit;
  final MeasureCategory category;
  final bool active;
  final int order;
}

/// Avaliação corporal. Todos os números são opcionais, menos a data.
class BodyAssessment {
  const BodyAssessment({
    this.id,
    required this.date,
    this.origin,
    this.values = const {},
    this.measures = const {},
    this.note,
  });

  final int? id;
  final DateTime date;
  final String? origin;

  /// Valores numéricos por métrica (chave = coluna do banco, ex.: `peso_kg`).
  final Map<String, double> values;

  /// Valores de medidas por `medida_tipo.id`.
  final Map<int, double> measures;
  final String? note;

  double? operator [](String key) => values[key];

  BodyAssessment copyWith({
    int? id,
    DateTime? date,
    String? origin,
    Map<String, double>? values,
    Map<int, double>? measures,
    String? note,
  }) =>
      BodyAssessment(
        id: id ?? this.id,
        date: date ?? this.date,
        origin: origin ?? this.origin,
        values: values ?? this.values,
        measures: measures ?? this.measures,
        note: note ?? this.note,
      );
}

/// Meta corporal (ex.: peso 75 kg). `metric` é uma coluna de avaliação ou
/// `medida:<id>`.
class BodyGoal {
  const BodyGoal({
    this.id,
    required this.metric,
    required this.target,
    this.targetDate,
    this.active = true,
  });

  final int? id;
  final String metric;
  final double target;
  final DateTime? targetDate;
  final bool active;
}

// ---------- Ficha de treino semanal ----------

enum PlanType {
  strength('musculacao', 'Musculação'),
  cardioCore('cardio_core', 'Cardio + core'),
  rest('descanso', 'Descanso');

  const PlanType(this.db, this.label);
  final String db;
  final String label;

  static PlanType fromDb(String v) => PlanType.values
      .firstWhere((t) => t.db == v, orElse: () => PlanType.strength);
}

/// Quantos exercícios por dia contam como meta cumprida.
const dailyExerciseGoal = 5;

const weekdayNames = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

/// Treino de um dia da semana (tabela `ficha_treino`).
class WorkoutPlan {
  const WorkoutPlan({
    this.id,
    required this.weekday,
    required this.name,
    required this.type,
    this.cardioMinMin,
    this.cardioMinMax,
    this.note,
    this.items = const [],
  });

  final int? id;

  /// 1 = segunda … 7 = domingo (igual a `DateTime.weekday`).
  final int weekday;
  final String name;
  final PlanType type;
  final int? cardioMinMin;
  final int? cardioMinMax;
  final String? note;
  final List<PlanItem> items;

  String get weekdayName => weekdayNames[weekday - 1];

  /// Meta de exercícios feitos no dia: 5 (ou todos, se o treino tiver menos).
  int get dailyGoal => items.length < dailyExerciseGoal
      ? items.length
      : dailyExerciseGoal;

  /// "25–35 min" (ou `null` sem cardio planejado).
  String? get cardioLabel {
    if (cardioMinMin == null && cardioMinMax == null) return null;
    if (cardioMinMin == null || cardioMinMax == null ||
        cardioMinMin == cardioMinMax) {
      return '${cardioMinMin ?? cardioMinMax} min';
    }
    return '$cardioMinMin–$cardioMinMax min';
  }

  WorkoutPlan copyWith({
    String? name,
    PlanType? type,
    int? cardioMinMin,
    int? cardioMinMax,
    bool clearCardio = false,
    String? note,
    List<PlanItem>? items,
  }) =>
      WorkoutPlan(
        id: id,
        weekday: weekday,
        name: name ?? this.name,
        type: type ?? this.type,
        cardioMinMin: clearCardio ? null : cardioMinMin ?? this.cardioMinMin,
        cardioMinMax: clearCardio ? null : cardioMinMax ?? this.cardioMinMax,
        note: note ?? this.note,
        items: items ?? this.items,
      );
}

/// Exercício dentro do treino (tabela `ficha_exercicio`) com substitutos.
class PlanItem {
  const PlanItem({
    this.id,
    required this.planId,
    required this.exercise,
    this.order = 0,
    this.sets = 3,
    this.repsMin,
    this.repsMax,
    this.perSide = false,
    this.restSec,
    this.incrementKg = 2.5,
    this.note,
    this.substitutes = const [],
  });

  final int? id;
  final int planId;
  final Exercise exercise;
  final int order;
  final int sets;
  final int? repsMin;

  /// `null` = "perto da falha" (sem teto).
  final int? repsMax;
  final bool perSide;
  final int? restSec;
  final double incrementKg;
  final String? note;

  /// Em ordem de preferência.
  final List<Exercise> substitutes;

  /// Principal + substitutos.
  List<Exercise> get options => [exercise, ...substitutes];

  /// "4 × 6–10", "3 × 10 por perna", "3 × 30–60 s", "4 × perto da falha".
  String get prescription {
    final unit = exercise.unit == ExerciseUnit.seconds ? ' s' : '';
    final String reps;
    if (repsMin == null && repsMax == null) {
      reps = 'perto da falha';
    } else if (repsMin == null || repsMax == null || repsMin == repsMax) {
      reps = '${repsMax ?? repsMin}$unit';
    } else {
      reps = '$repsMin–$repsMax$unit';
    }
    return '$sets × $reps${perSide ? ' por ${exercise.group == 'braços' ? 'braço' : 'perna'}' : ''}';
  }

  PlanItem copyWith({
    int? sets,
    int? repsMin,
    int? repsMax,
    bool clearReps = false,
    bool? perSide,
    int? restSec,
    double? incrementKg,
    String? note,
    int? order,
    List<Exercise>? substitutes,
  }) =>
      PlanItem(
        id: id,
        planId: planId,
        exercise: exercise,
        order: order ?? this.order,
        sets: sets ?? this.sets,
        repsMin: clearReps ? repsMin : repsMin ?? this.repsMin,
        repsMax: clearReps ? repsMax : repsMax ?? this.repsMax,
        perSide: perSide ?? this.perSide,
        restSec: restSec ?? this.restSec,
        incrementKg: incrementKg ?? this.incrementKg,
        note: note ?? this.note,
        substitutes: substitutes ?? this.substitutes,
      );
}

/// Uma série registrada (tabela `serie`).
class SetLog {
  const SetLog({
    this.id,
    required this.dayId,
    this.planItemId,
    required this.exerciseId,
    required this.number,
    this.loadKg,
    required this.reps,
  });

  final int? id;
  final int dayId;
  final int? planItemId;

  /// Exercício realmente feito (principal ou substituto).
  final int exerciseId;

  /// 1, 2, 3…
  final int number;

  /// `null` = peso do corpo.
  final double? loadKg;

  /// Repetições (ou segundos, se o exercício for medido em segundos).
  final double reps;
}

/// Séries de um exercício numa data (a "última vez").
class SetSession {
  const SetSession({required this.date, required this.sets});
  final DateTime date;
  final List<SetLog> sets;
}
