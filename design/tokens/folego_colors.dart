// Paleta do Fôlego — identidade "ar e brasa" (ver design/README.md).
//
// Substitui a classe FolegoColors de lib/app/theme.dart. O azul-gelo ("ar") é
// a cor de ação e de progresso; a brasa é o esforço: recordes, sequência,
// cronômetro de descanso e esforço alto. As duas nunca disputam a mesma tela
// em grande quantidade: brasa é tempero.

import 'package:material_ui/material_ui.dart';

abstract final class FolegoColors {
  // Superfícies
  static const background = Color(0xFF0D0F12);
  static const surface = Color(0xFF15181D);
  static const surfaceHigh = Color(0xFF1E2229);
  static const surfaceHighest = Color(0xFF272C34);
  static const border = Color(0xFF272C34);
  static const borderStrong = Color(0xFF353B45);

  // Texto
  static const text = Color(0xFFEEF1F4);
  static const textSecondary = Color(0xFF98A2AE);
  static const textFaint = Color(0xFF5F6873);

  // Marca: ar (ação, progresso, seleção)
  static const accent = Color(0xFFA9D2F5);
  static const accentStrong = Color(0xFFC9E3FA);
  static const accentSoft = Color(0xFF1B2633);

  /// Texto sobre o azul-gelo é sempre escuro.
  static const onAccent = Color(0xFF0D0F12);

  // Brasa: esforço, recorde, sequência, descanso
  static const ember = Color(0xFFF27C4A);
  static const emberSoft = Color(0xFF2A1A12);

  // Estados (sempre com texto ou ícone)
  static const positive = Color(0xFF6BD4A2);
  static const positiveSoft = Color(0xFF13261E);
  static const warning = Color(0xFFF2B65A);
  static const error = Color(0xFFF2706B);
  static const errorSoft = Color(0xFF2B1716);

  /// Séries de gráfico, nesta ordem.
  static const chart = <Color>[
    Color(0xFFA9D2F5), // ar
    Color(0xFFF27C4A), // brasa
    Color(0xFF6BD4A2), // menta
    Color(0xFFB9A6E8), // lavanda
    Color(0xFFE8C76B), // areia
    Color(0xFF7D8794), // cinza
  ];

  // Compatibilidade enquanto a troca acontece (remover na Etapa 8).
  @Deprecated('Use accent')
  static const lime = accent;
  @Deprecated('Use onAccent')
  static const onLime = onAccent;
  @Deprecated('Use ember')
  static const bold = ember;
}

const headingFont = 'BarlowSemiCondensed';
const bodyFont = 'Barlow';
