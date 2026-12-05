import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color _crema = Color(0xFFFFF6F3);
  static const Color _rosa = Color(0xFFB84A67);
  static const Color _rosaSuave = Color(0xFFFFD9E2);
  static const Color _durazno = Color(0xFFD97C5E);
  static const Color _textoCalido = Color(0xFF332427);

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _rosa,
          brightness: Brightness.light,
        ).copyWith(
          primary: _rosa,
          onPrimary: Colors.white,
          primaryContainer: _rosaSuave,
          onPrimaryContainer: const Color(0xFF40001D),
          secondary: _durazno,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFFFDBCE),
          onSecondaryContainer: const Color(0xFF3E1300),
          tertiary: const Color(0xFFB58A4D),
          surface: _crema,
          onSurface: _textoCalido,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFFFF3F1),
          surfaceContainer: const Color(0xFFFCEAE7),
          surfaceContainerHigh: const Color(0xFFF7E0DC),
          surfaceContainerHighest: const Color(0xFFF1D6D2),
          outline: const Color(0xFF8C6F75),
          outlineVariant: const Color(0xFFE7C4CB),
        );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _crema,
      appBarTheme: const AppBarTheme(
        backgroundColor: _crema,
        foregroundColor: _textoCalido,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: _rosaSuave,
        elevation: 2,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _rosa,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _rosa,
          foregroundColor: Colors.white,
          shape: roundedShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _rosa,
          side: BorderSide(color: colorScheme.outlineVariant),
          shape: roundedShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _rosa),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _rosa, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondaryContainer,
        labelStyle: TextStyle(
          color: colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      listTileTheme: ListTileThemeData(iconColor: _rosa),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: _rosa),
    );
  }
}
