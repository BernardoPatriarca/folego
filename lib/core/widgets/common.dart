// Widgets reutilizados por várias telas.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../utils/format.dart';

/// Título de seção em caixa normal (15/600).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: bodyFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: FolegoColors.text,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Cartão padrão: superfície sem borda, cantos de 20 px.
///
/// [highlight] é a variante de destaque (treino do dia, última avaliação):
/// fundo em ar suave, cantos de 24 px e anéis finos de "respiração" no canto
/// superior direito.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.onLongPress,
    this.color,
    this.highlight = false,
  });

  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(highlight ? 24 : 20);
    final content = Padding(
      padding: padding ?? EdgeInsets.all(highlight ? 18 : 16),
      child: child,
    );
    return Card(
      color: color ?? (highlight ? FolegoColors.accentSoft : null),
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: highlight
            ? CustomPaint(painter: const BreathRings(), child: content)
            : content,
      ),
    );
  }
}

/// Anéis concêntricos finos e transparentes no canto superior direito.
class BreathRings extends CustomPainter {
  const BreathRings();

  @override
  void paint(Canvas canvas, Size size) {
    // Círculo de 200 px, 60 px para fora à direita e 30 px acima, com dois
    // halos de 22 px quase transparentes em volta.
    final center = Offset(size.width - 40, 70);
    void ring(double radius, double width, double alpha) => canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = FolegoColors.accent.withValues(alpha: alpha),
    );
    ring(100, 1.5, 0.14);
    ring(111, 22, 0.04);
    ring(133, 22, 0.03);
  }

  @override
  bool shouldRepaint(BreathRings oldDelegate) => false;
}

/// Título de tela com subtítulo opcional em cima (data, "Superior B · 2 de 5").
/// Use no `title` de [AppBar] com [screenAppBar].
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).appBarTheme.titleTextStyle;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: FolegoColors.textSecondary,
              ),
            ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subtitle == null ? t : t?.copyWith(fontSize: 26),
          ),
        ],
      ),
    );
  }
}

/// AppBar das telas: título grande à esquerda, subtítulo opcional em cima e
/// ações em botões quadrados.
AppBar screenAppBar({
  required String title,
  String? subtitle,
  List<Widget>? actions,
  Widget? leading,
  bool automaticallyImplyLeading = true,
  PreferredSizeWidget? bottom,
}) => AppBar(
  toolbarHeight: subtitle == null ? 64 : 76,
  leading: leading,
  automaticallyImplyLeading: automaticallyImplyLeading,
  title: ScreenTitle(title, subtitle: subtitle),
  actions: [...?actions, const SizedBox(width: 12)],
  bottom: bottom,
);

/// Ação de cabeçalho: botão quadrado de 40 px com fundo de card.
class HeaderAction extends StatelessWidget {
  const HeaderAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          backgroundColor: FolegoColors.surface,
          foregroundColor: FolegoColors.textSecondary,
          fixedSize: const Size(40, 40),
          minimumSize: const Size(40, 40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

/// Chip pequeno informativo (não clicável): "3 de 5", "Suba para 52,5 kg".
class InfoChip extends StatelessWidget {
  const InfoChip(
    this.label, {
    super.key,
    this.icon,
    this.tone = ChipTone.neutral,
  });
  final String label;
  final IconData? icon;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      ChipTone.neutral => (
        FolegoColors.surfaceHigh,
        FolegoColors.textSecondary,
      ),
      ChipTone.accent => (FolegoColors.accentSoft, FolegoColors.accent),
      ChipTone.ember => (FolegoColors.emberSoft, FolegoColors.ember),
      ChipTone.positive => (FolegoColors.positiveSoft, FolegoColors.positive),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
                fontFeatures: tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ChipTone { neutral, accent, ember, positive }

/// Check quadrado de meta/série: 26 px, raio 8; marcado em ar com ✓ escuro.
class SquareCheck extends StatelessWidget {
  const SquareCheck({super.key, required this.checked, this.size = 26});
  final bool checked;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? FolegoColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: checked ? FolegoColors.accent : FolegoColors.borderStrong,
          width: 1.5,
        ),
      ),
      child: checked
          ? Icon(Icons.check, size: size * 0.65, color: FolegoColors.onAccent)
          : null,
    );
  }
}

/// Número grande com rótulo, lido por inteiro pelo leitor de tela.
class BigStat extends StatelessWidget {
  const BigStat({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.semanticsLabel,
    this.size = 38,
    this.color = FolegoColors.text,
    this.footer,
  });

  final String label;
  final String value;
  final String? unit;
  final String? semanticsLabel;
  final double size;
  final Color color;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? '$label, $value ${unit ?? ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: bodyFont,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: FolegoColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: numberStyle(size, color: color),
                ),
                if (unit != null && unit!.isNotEmpty)
                  TextSpan(
                    text: unit == '%' ? '%' : ' $unit', // "60%" colado
                    style: numberStyle(
                      size >= 30 ? 16 : size * 0.5,
                      color: FolegoColors.textSecondary,
                      weight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 4), footer!],
        ],
      ),
    );
  }
}

/// Barra de progresso arredondada.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.height = 6, this.color});
  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        color: color ?? FolegoColors.accent,
        backgroundColor: FolegoColors.surfaceHighest,
      ),
    );
  }
}

/// Selo de meta ousada: cor + ícone + texto (nunca só a cor).
class BoldTag extends StatelessWidget {
  const BoldTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FolegoColors.emberSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            size: 14,
            color: FolegoColors.ember,
          ),
          SizedBox(width: 4),
          Text(
            'Ousada',
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: FolegoColors.ember,
            ),
          ),
        ],
      ),
    );
  }
}

/// Aviso em areia com ícone (meta ousada etc.).
class WarningLine extends StatelessWidget {
  const WarningLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          color: FolegoColors.warning,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: FolegoColors.warning, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

/// Estado vazio amigável.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: FolegoColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FolegoColors.textSecondary),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Aviso discreto dos cálculos corporais.
class HealthDisclaimer extends StatelessWidget {
  const HealthDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: FolegoColors.textSecondary),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'Valores informativos, não substituem avaliação profissional.',
              style: TextStyle(fontSize: 12, color: FolegoColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Variação com sinal e unidade: "▼ 0,6 kg desde a anterior".
///
/// [improved] diz se a mudança foi boa para a meta: melhorou em menta,
/// piorou em brasa; sem meta (null), neutro. A seta e o sinal vão sempre
/// junto, então nada depende só da cor.
class VariationText extends StatelessWidget {
  const VariationText({
    super.key,
    required this.delta,
    required this.unit,
    this.suffix = '',
    this.decimals = 1,
    this.improved,
  });

  final double? delta;
  final String unit;
  final String suffix;
  final int decimals;
  final bool? improved;

  @override
  Widget build(BuildContext context) {
    if (delta == null) return const SizedBox.shrink();
    final u = unit.isEmpty ? '' : ' $unit';
    // Seta desenhada como ícone (a Barlow não tem ▲/▼).
    final arrow = delta! > 0
        ? Icons.arrow_drop_up
        : delta! < 0
            ? Icons.arrow_drop_down
            : Icons.drag_handle;
    final color = delta == 0 || improved == null
        ? FolegoColors.textSecondary
        : improved!
            ? FolegoColors.positive
            : FolegoColors.ember;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(arrow, size: delta == 0 ? 14 : 20, color: color),
        Flexible(
          child: Text(
            '${fmtSigned(delta!, decimals: decimals)}$u$suffix',
            style: TextStyle(
                fontFamily: bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: tabular),
          ),
        ),
      ],
    );
  }
}

/// Campo numérico com teclado decimal e vírgula.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.validator,
    this.decimal = true,
    this.autofocus = false,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? Function(String?)? validator;
  final bool decimal;
  final bool autofocus;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      textInputAction: textInputAction,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
        ),
      ],
      // Números em Barlow Semi Condensed, algarismos tabulares.
      style: numberStyle(18, weight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
      ),
      validator: validator,
      onChanged: onChanged,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}

/// Botão que mostra uma data e abre o seletor.
class DateButton extends StatelessWidget {
  const DateButton({
    super.key,
    required this.date,
    required this.onChanged,
    this.label = 'Data',
    this.firstDate,
    this.lastDate,
  });

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final String label;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.calendar_today, size: 18),
      label: Text('$label: ${fmtDate(date)}'),
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: firstDate ?? DateTime(1900),
          lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Diálogo de confirmação. Devolve `true` se o usuário confirmar.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Excluir',
  bool destructive = true,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: FolegoColors.error,
                  foregroundColor: FolegoColors.onAccent,
                )
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// SnackBar com "Desfazer".
void showUndoSnack(BuildContext context, String message, VoidCallback onUndo) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(label: 'Desfazer', onPressed: onUndo),
    ),
  );
}

void showMessage(BuildContext context, String message, {IconData? icon}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: FolegoColors.accent),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

/// Carregamento e erro padrão para `AsyncValue`.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(),
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key});
  final Object error;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        'Algo deu errado: $error',
        textAlign: TextAlign.center,
        style: const TextStyle(color: FolegoColors.error),
      ),
    ),
  );
}
