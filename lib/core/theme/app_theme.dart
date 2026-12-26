import 'package:flutter/material.dart';

/// The colours of the brand. Everything else comes from the [ColorScheme].
abstract final class BrandColors {
  /// Sand, for decoration only: text on it has to be dark.
  static const Color sand = Color(0xFFCDAE8A);
  static const Color charcoal = Color(0xFF36454F);
}

/// The look of the app: sand coloured paper, dark ink and bronze.
abstract final class AppTheme {
  static const String fontFamily = 'Cairo';

  static final ThemeData light = _build(_lightScheme);
  static final ThemeData dark = _build(_darkScheme);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF7F5F39),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFF3E3CD),
    onPrimaryContainer: Color(0xFF3B2A14),
    secondary: BrandColors.charcoal,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDDE5EA),
    onSecondaryContainer: Color(0xFF1B262C),
    tertiary: Color(0xFF2E6B3F),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFD8EEDB),
    onTertiaryContainer: Color(0xFF0E3319),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF5C1712),
    surface: Color(0xFFFFFBF6),
    onSurface: Color(0xFF241F1A),
    onSurfaceVariant: Color(0xFF5C5246),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFAF4EC),
    surfaceContainer: Color(0xFFF5EDE3),
    surfaceContainerHigh: Color(0xFFEFE6DA),
    surfaceContainerHighest: Color(0xFFE9DFD2),
    outline: Color(0xFF857868),
    outlineVariant: Color(0xFFDDD1C1),
    inverseSurface: Color(0xFF38322B),
    onInverseSurface: Color(0xFFFAF0E4),
    inversePrimary: Color(0xFFE0BF95),
    surfaceTint: Colors.transparent,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFE0BF95),
    onPrimary: Color(0xFF3A270D),
    primaryContainer: Color(0xFF5B4324),
    onPrimaryContainer: Color(0xFFF9DFC0),
    secondary: Color(0xFFB5C8D3),
    onSecondary: Color(0xFF20313A),
    secondaryContainer: Color(0xFF374852),
    onSecondaryContainer: Color(0xFFD9E5EC),
    tertiary: Color(0xFF8FD3A0),
    onTertiary: Color(0xFF0D3819),
    tertiaryContainer: Color(0xFF24502F),
    onTertiaryContainer: Color(0xFFC3EFCB),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF7A2520),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF16130F),
    onSurface: Color(0xFFEDE4DA),
    onSurfaceVariant: Color(0xFFCFC3B4),
    surfaceContainerLowest: Color(0xFF110E0B),
    surfaceContainerLow: Color(0xFF1E1A16),
    surfaceContainer: Color(0xFF24201B),
    surfaceContainerHigh: Color(0xFF2F2A24),
    surfaceContainerHighest: Color(0xFF3A342E),
    outline: Color(0xFF988C7D),
    outlineVariant: Color(0xFF4A4238),
    inverseSurface: Color(0xFFEDE4DA),
    onInverseSurface: Color(0xFF332E27),
    inversePrimary: Color(0xFF7F5F39),
    surfaceTint: Colors.transparent,
  );

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(colorScheme: colors, fontFamily: fontFamily);
    // Cairo has tall lines. Less height keeps headings together.
    final text = base.textTheme
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(letterSpacing: 0),
          bodyMedium: base.textTheme.bodyMedium
              ?.copyWith(letterSpacing: 0, height: 1.55),
          bodySmall: base.textTheme.bodySmall?.copyWith(letterSpacing: 0),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          labelMedium: base.textTheme.labelMedium?.copyWith(letterSpacing: 0),
          labelSmall: base.textTheme.labelSmall?.copyWith(letterSpacing: 0),
        )
        .apply(
          bodyColor: colors.onSurface,
          displayColor: colors.onSurface,
        );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonSize = Size(64, 52);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 12);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          textStyle: text.labelLarge,
          shape: rounded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          textStyle: text.labelLarge,
          side: BorderSide(color: colors.outline),
          shape: rounded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
          shape: rounded,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerLow,
        selectedColor: colors.primaryContainer,
        checkmarkColor: colors.onPrimaryContainer,
        side: BorderSide(color: colors.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(colors.outline),
        enabledBorder: border(colors.outline),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
        disabledBorder: border(colors.outlineVariant),
        hintStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        errorMaxLines: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.primaryContainer,
        selectedIconTheme: IconThemeData(color: colors.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: text.labelMedium
            ?.copyWith(fontWeight: FontWeight.w700, color: colors.onSurface),
        unselectedLabelTextStyle:
            text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.onSurfaceVariant,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle:
            text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerLow,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 640),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        contentTextStyle:
            text.bodyMedium?.copyWith(color: colors.onInverseSurface),
        actionTextColor: colors.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
      ),
    );
  }
}
