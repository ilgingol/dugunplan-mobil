// P-1.1, P-1.4
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const wine = Color(0xff652e42),
      gold = Color(0xffc7a66a),
      ink = Color(0xff282428),
      paper = Color(0xfffcf9f6),
      line = Color(0xffebdfda),
      muted = Color(0xff715f64),
      blush = Color(0xfff3e6e7);
}

const successColor = Color(0xff285c43);

abstract final class AppTypography {
  static TextStyle serif(
    double size, {
    Color color = AppColors.wine,
    bool italic = false,
  }) => TextStyle(
    fontFamily: 'Libre',
    fontSize: size,
    height: 1.28,
    letterSpacing: -.5,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontWeight: FontWeight.w400,
    color: color,
  );
}

abstract final class AppSpacing {
  static const page = EdgeInsets.symmetric(horizontal: 20),
      inset = EdgeInsets.all(16);
}

abstract final class AppRadius {
  static final card = BorderRadius.circular(20),
      field = BorderRadius.circular(14);
}

abstract final class AppShadows {
  static const soft = BoxShadow(
    color: Color(0x10652e42),
    blurRadius: 20,
    offset: Offset(0, 5),
  );
}

ThemeData buildTheme() {
  const c = ColorScheme.light(
    primary: AppColors.wine,
    onPrimary: Colors.white,
    primaryContainer: AppColors.blush,
    onPrimaryContainer: AppColors.wine,
    secondary: AppColors.wine,
    secondaryContainer: AppColors.blush,
    onSecondaryContainer: AppColors.wine,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: Color(0xff88757a),
    outlineVariant: AppColors.line,
    error: Color(0xffb3261e),
    surfaceTint: Colors.transparent,
  );
  final field = OutlineInputBorder(
    borderRadius: AppRadius.field,
    borderSide: const BorderSide(color: Color(0xffbbaaae)),
  );
  final shape = RoundedRectangleBorder(borderRadius: AppRadius.field);
  return ThemeData(
    useMaterial3: true,
    colorScheme: c,
    scaffoldBackgroundColor: AppColors.paper,
    textTheme: TextTheme(
      titleLarge: AppTypography.serif(22),
      titleMedium: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      titleSmall: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        height: 1.42,
        color: AppColors.ink,
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.wine,
      scrolledUnderElevation: 0,
      titleTextStyle: AppTypography.serif(20),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(
        borderSide: const BorderSide(color: AppColors.wine, width: 1.6),
      ),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        textStyle: const TextStyle(
          fontFamily: "Roboto",
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        shape: shape,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.paper,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.wine,
      shape: shape,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.blush,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          color: s.contains(WidgetState.selected)
              ? AppColors.wine
              : AppColors.muted,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
        ),
      ),
    ),
  );
}
