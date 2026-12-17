// Tema escuro do Fôlego: identidade "ar e brasa" (ver design/README.md).
//
// O azul-gelo ("ar") é a cor de ação e de progresso; a brasa é o esforço:
// recordes, sequência, cronômetro de descanso e esforço alto. As duas nunca
// disputam a mesma tela em grande quantidade: brasa é tempero.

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

  /// Barras de semanas anteriores (a atual vai em [accent]).
  static const barMuted = Color(0xFF2E3A48);

  /// Séries de gráfico, nesta ordem.
  static const chart = <Color>[
    Color(0xFFA9D2F5), // ar
    Color(0xFFF27C4A), // brasa
    Color(0xFF6BD4A2), // menta
    Color(0xFFB9A6E8), // lavanda
    Color(0xFFE8C76B), // areia
    Color(0xFF7D8794), // cinza
  ];
}

const headingFont = 'BarlowSemiCondensed';
const bodyFont = 'Barlow';
const tabular = [FontFeature.tabularFigures()];

/// Estilo para números grandes (Barlow Semi Condensed, algarismos tabulares).
TextStyle numberStyle(double size,
        {Color color = FolegoColors.text, FontWeight weight = FontWeight.w600}) =>
    TextStyle(
      fontFamily: headingFont,
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: tabular,
      height: 1.1,
    );

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: FolegoColors.accent,
    onPrimary: FolegoColors.onAccent,
    primaryContainer: FolegoColors.accentSoft,
    onPrimaryContainer: FolegoColors.accent,
    secondary: FolegoColors.accent,
    onSecondary: FolegoColors.onAccent,
    secondaryContainer: FolegoColors.accentSoft,
    onSecondaryContainer: FolegoColors.accentStrong,
    tertiary: FolegoColors.ember,
    onTertiary: FolegoColors.onAccent,
    tertiaryContainer: FolegoColors.emberSoft,
    onTertiaryContainer: FolegoColors.ember,
    error: FolegoColors.error,
    onError: FolegoColors.onAccent,
    errorContainer: FolegoColors.errorSoft,
    onErrorContainer: FolegoColors.error,
    surface: FolegoColors.background,
    onSurface: FolegoColors.text,
    onSurfaceVariant: FolegoColors.textSecondary,
    surfaceDim: FolegoColors.background,
    surfaceBright: FolegoColors.surfaceHighest,
    surfaceContainerLowest: FolegoColors.background,
    surfaceContainerLow: FolegoColors.surface,
    surfaceContainer: FolegoColors.surface,
    surfaceContainerHigh: FolegoColors.surfaceHigh,
    surfaceContainerHighest: FolegoColors.surfaceHighest,
    outline: FolegoColors.borderStrong,
    outlineVariant: FolegoColors.border,
    inverseSurface: FolegoColors.text,
    onInverseSurface: FolegoColors.background,
    inversePrimary: FolegoColors.accentSoft,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  TextStyle h(double size, [FontWeight w = FontWeight.w600]) => TextStyle(
      fontFamily: headingFont,
      fontSize: size,
      fontWeight: w,
      color: FolegoColors.text,
      letterSpacing: 0,
      fontFeatures: tabular);
  TextStyle b(double size,
          [FontWeight w = FontWeight.w400, Color c = FolegoColors.text]) =>
      TextStyle(
          fontFamily: bodyFont,
          fontSize: size,
          fontWeight: w,
          color: c,
          letterSpacing: 0);

  final textTheme = TextTheme(
    displayLarge: h(56),
    displayMedium: h(44),
    displaySmall: h(36),
    headlineLarge: h(32),
    headlineMedium: h(28),
    headlineSmall: h(24),
    titleLarge: h(22, FontWeight.w600),
    titleMedium: b(16, FontWeight.w600),
    titleSmall: b(14, FontWeight.w600),
    bodyLarge: b(16),
    bodyMedium: b(14),
    bodySmall: b(12.5, FontWeight.w400, FolegoColors.textSecondary),
    labelLarge: b(14, FontWeight.w600),
    labelMedium: b(12.5, FontWeight.w500),
    labelSmall: b(11.5, FontWeight.w500, FolegoColors.textSecondary),
  );

  RoundedRectangleBorder radius(double r) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

  OutlineInputBorder inputBorder([BorderSide side = BorderSide.none]) =>
      OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: side);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: FolegoColors.background,
    canvasColor: FolegoColors.background,
    fontFamily: bodyFont,
    textTheme: textTheme,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: FolegoColors.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: FolegoColors.text,
      centerTitle: false,
      titleSpacing: 20,
      toolbarHeight: 64,
      titleTextStyle: h(30, FontWeight.w600),
      iconTheme: const IconThemeData(color: FolegoColors.textSecondary),
      actionsIconTheme: const IconThemeData(color: FolegoColors.textSecondary),
    ),
    cardTheme: CardThemeData(
      color: FolegoColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: radius(20),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: FolegoColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: FolegoColors.accentSoft,
      indicatorShape: radius(15),
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? FolegoColors.accent
              : FolegoColors.textFaint)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => b(
          11.5,
          FontWeight.w600,
          s.contains(WidgetState.selected)
              ? FolegoColors.text
              : FolegoColors.textFaint)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FolegoColors.accent,
        foregroundColor: FolegoColors.onAccent,
        disabledBackgroundColor: FolegoColors.surfaceHigh,
        disabledForegroundColor: FolegoColors.textFaint,
        minimumSize: const Size(48, 52),
        shape: radius(16),
        textStyle: b(15.5, FontWeight.w700),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: FolegoColors.surfaceHighest,
        foregroundColor: FolegoColors.text,
        elevation: 0,
        minimumSize: const Size(48, 48),
        shape: radius(14),
        textStyle: b(14.5, FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FolegoColors.text,
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: FolegoColors.borderStrong),
        shape: radius(14),
        textStyle: b(14.5, FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: FolegoColors.accent,
        minimumSize: const Size(48, 48),
        shape: radius(12),
        textStyle: b(14, FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: FolegoColors.textSecondary,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: FolegoColors.accent,
      foregroundColor: FolegoColors.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: radius(18),
      extendedTextStyle: b(15, FontWeight.w700),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: FolegoColors.surfaceHigh,
      selectedColor: FolegoColors.accentSoft,
      disabledColor: FolegoColors.surface,
      // O chip só resolve a cor por estado (não o estilo inteiro).
      labelStyle: b(13.5, FontWeight.w600).copyWith(
          color: WidgetStateColor.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? FolegoColors.accent
                  : FolegoColors.textSecondary)),
      secondaryLabelStyle: b(13.5, FontWeight.w600, FolegoColors.accent),
      checkmarkColor: FolegoColors.accent,
      iconTheme:
          const IconThemeData(color: FolegoColors.textSecondary, size: 18),
      side: BorderSide.none,
      shape: radius(10),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FolegoColors.surfaceHigh,
      labelStyle: b(14, FontWeight.w500, FolegoColors.textSecondary),
      floatingLabelStyle: b(14, FontWeight.w500, FolegoColors.accent),
      hintStyle: b(14, FontWeight.w400, FolegoColors.textFaint),
      helperStyle: b(12, FontWeight.w400, FolegoColors.textSecondary),
      prefixIconColor: FolegoColors.textSecondary,
      suffixIconColor: FolegoColors.textSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: inputBorder(),
      enabledBorder: inputBorder(),
      disabledBorder: inputBorder(),
      focusedBorder: inputBorder(
          const BorderSide(color: FolegoColors.accent, width: 1.5)),
      errorBorder:
          inputBorder(const BorderSide(color: FolegoColors.error, width: 1)),
      focusedErrorBorder:
          inputBorder(const BorderSide(color: FolegoColors.error, width: 1.5)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FolegoColors.surfaceHighest,
      contentTextStyle: b(14, FontWeight.w500),
      actionTextColor: FolegoColors.accent,
      elevation: 0,
      shape: radius(14),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: FolegoColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: radius(24),
      titleTextStyle: h(22, FontWeight.w600),
      contentTextStyle: b(14, FontWeight.w400, FolegoColors.textSecondary),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: FolegoColors.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: FolegoColors.surface,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: FolegoColors.borderStrong,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: FolegoColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: radius(14),
      textStyle: b(14, FontWeight.w500),
    ),
    dividerTheme: const DividerThemeData(color: FolegoColors.border, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: FolegoColors.textSecondary,
      titleTextStyle: b(15, FontWeight.w600),
      subtitleTextStyle: b(12.5, FontWeight.w400, FolegoColors.textSecondary),
      minVerticalPadding: 12,
      shape: radius(14),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: FolegoColors.accent,
      linearTrackColor: FolegoColors.surfaceHighest,
      circularTrackColor: FolegoColors.surfaceHighest,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(3),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: FolegoColors.accent,
      inactiveTrackColor: FolegoColors.surfaceHighest,
      thumbColor: FolegoColors.accent,
      overlayColor: Color(0x29A9D2F5),
      valueIndicatorColor: FolegoColors.surfaceHighest,
      activeTickMarkColor: FolegoColors.onAccent,
      inactiveTickMarkColor: FolegoColors.borderStrong,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? FolegoColors.onAccent
              : FolegoColors.textSecondary),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? FolegoColors.accent
              : FolegoColors.surfaceHighest),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? FolegoColors.accent
              : FolegoColors.borderStrong),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? FolegoColors.accent
              : Colors.transparent),
      checkColor: const WidgetStatePropertyAll(FolegoColors.onAccent),
      side: const BorderSide(color: FolegoColors.borderStrong, width: 1.5),
      shape: radius(8),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? FolegoColors.accent
              : FolegoColors.borderStrong),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? FolegoColors.surfaceHighest
                : FolegoColors.surface),
        foregroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? FolegoColors.text
                : FolegoColors.textSecondary),
        iconColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? FolegoColors.accent
                : FolegoColors.textSecondary),
        side: const WidgetStatePropertyAll(
            BorderSide(color: FolegoColors.surface, width: 4)),
        shape: WidgetStatePropertyAll(radius(14)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        textStyle: WidgetStatePropertyAll(b(14.5, FontWeight.w600)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: FolegoColors.text,
      unselectedLabelColor: FolegoColors.textSecondary,
      indicatorColor: FolegoColors.accent,
      dividerColor: FolegoColors.border,
      labelStyle: b(14, FontWeight.w600),
      unselectedLabelStyle: b(14, FontWeight.w500),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: FolegoColors.surfaceHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: b(12.5, FontWeight.w500),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: FolegoColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: radius(24),
      headerForegroundColor: FolegoColors.text,
      todayBorder: const BorderSide(color: FolegoColors.ember, width: 1.5),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: FolegoColors.surface,
      shape: radius(24),
      elevation: 0,
    ),
  );
}
