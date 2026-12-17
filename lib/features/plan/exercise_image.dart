// Pictograma do exercício (SVG empacotado), com o ícone do grupo muscular
// como reserva para exercícios sem desenho próprio.
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exercise_images.dart';
import '../../domain/models.dart';

class ExerciseImage extends StatelessWidget {
  const ExerciseImage(this.exercise, {super.key, this.size = 56});

  final Exercise exercise;
  final double size;

  @override
  Widget build(BuildContext context) {
    final group = SvgPicture.asset(
      groupImageAsset(exercise.group),
      width: size,
      height: size,
      errorBuilder: (_, _, _) => Icon(Icons.fitness_center,
          size: size * 0.5, color: FolegoColors.textSecondary),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: FolegoColors.surfaceHigh,
          // 13 px nas listas, 18–22 px nos destaques.
          borderRadius: BorderRadius.circular(size <= 60
              ? 13
              : size <= 120
                  ? 18
                  : 22),
        ),
        clipBehavior: Clip.antiAlias,
        // Sem chave gravada, tenta pelo nome (ex.: exercícios do catálogo
        // original); se não houver desenho, cai no ícone do grupo.
        child: SvgPicture.asset(
          exerciseImageAsset(
              exercise.image ?? exerciseImageKey(exercise.name)),
          width: size,
          height: size,
          errorBuilder: (_, _, _) => group,
        ),
      ),
    );
  }
}

/// Mostra a ilustração grande num diálogo (toque na miniatura).
Future<void> showExerciseImage(BuildContext context, Exercise exercise) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(exercise.name),
      content: Center(
        heightFactor: 1,
        child: ExerciseImage(exercise,
            size: (MediaQuery.sizeOf(ctx).width - 128).clamp(120.0, 280.0)),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
      ],
    ),
  );
}
