// Aba Mais: atalhos para catálogo, regras, metas, backup e sobre.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/widgets/common.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final rule = ref.watch(goldenRuleProvider).value;
    final cardio = ref.watch(cardioWeeklyGoalProvider).value;

    Widget tile(IconData icon, String title, String route, {String? sub}) =>
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: FolegoColors.surfaceHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: FolegoColors.accent),
          ),
          title: Text(title),
          subtitle: sub == null ? null : Text(sub),
          trailing: const Icon(
            Icons.chevron_right,
            color: FolegoColors.textFaint,
          ),
          onTap: () => context.push(route),
        );

    /// Seção em card, com divisórias finas entre as linhas.
    Widget group(List<Widget> tiles) => AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, t) in tiles.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 64),
            t,
          ],
        ],
      ),
    );

    return Scaffold(
      appBar: screenAppBar(title: 'Mais'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          children: [
            const SectionTitle('Você'),
            group([
              tile(
                Icons.person_outline,
                'Perfil',
                '/mais/perfil',
                sub: profile?.name,
              ),
              tile(
                Icons.flag_outlined,
                'Metas corporais',
                '/mais/metas-corporais',
              ),
              tile(Icons.receipt_long_outlined, 'Extrato semanal', '/extrato'),
            ]),
            const SectionTitle('Treino'),
            group([
              tile(
                Icons.event_note_outlined,
                'Ficha de treino',
                '/mais/ficha',
                sub: 'Treinos da semana, séries e substitutos',
              ),
              tile(
                Icons.timer_outlined,
                'Cronômetro',
                '/mais/cronometro',
                sub: 'Descanso automático, som e vibração',
              ),
              tile(Icons.fitness_center, 'Exercícios', '/mais/exercicios'),
              tile(Icons.straighten, 'Tipos de medida', '/mais/medidas'),
              tile(
                Icons.trending_up,
                'Regra de ouro',
                '/mais/regra',
                sub: rule == null
                    ? null
                    : 'Fator ${rule.factor.toStringAsFixed(2).replaceAll('.', ',')} · '
                          'últimas ${rule.window} sessões',
              ),
              tile(
                Icons.calendar_view_week,
                'Semana e cardio',
                '/mais/semana',
                sub: cardio == null ? null : 'Meta: $cardio min por semana',
              ),
            ]),
            const SectionTitle('Dados'),
            group([
              tile(
                Icons.backup_outlined,
                'Backup e importação',
                '/mais/backup',
                sub: 'Exportar, restaurar e importar CSV',
              ),
              tile(Icons.info_outline, 'Sobre', '/mais/sobre'),
            ]),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
