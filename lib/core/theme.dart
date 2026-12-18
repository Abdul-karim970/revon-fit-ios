import 'package:material_ui/material_ui.dart';

/// Black, white, metallic silver and glowing gold, from the Revon Fit AI logo.
abstract final class Palette {
  static const ink = Color(0xFF0B0B0C);
  static const card = Color(0xFF18181B);
  static const raised = Color(0xFF242428);
  static const line = Color(0xFF34343A);
  static const gold = Color(0xFFF7B90F);
  static const silver = Color(0xFFB9BDC5);
  static const muted = Color(0xFF9A9DA6);
  static const red = Color(0xFFFF8A80);
  static const green = Color(0xFF6FD49A);
}

const condensed = 'BarlowCondensed';

ThemeData revonTheme() {
  const scheme = ColorScheme.dark(
    primary: Palette.gold,
    onPrimary: Palette.ink,
    secondary: Palette.silver,
    onSecondary: Palette.ink,
    surface: Palette.ink,
    onSurface: Colors.white,
    onSurfaceVariant: Palette.silver,
    surfaceContainerLowest: Palette.ink,
    surfaceContainerLow: Palette.card,
    surfaceContainer: Palette.card,
    surfaceContainerHigh: Palette.raised,
    surfaceContainerHighest: Palette.raised,
    outline: Palette.muted,
    outlineVariant: Palette.line,
    error: Palette.red,
    onError: Palette.ink,
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Barlow', scaffoldBackgroundColor: Palette.ink);
  TextStyle head(double size, [FontWeight weight = FontWeight.w700]) =>
      TextStyle(fontFamily: condensed, fontSize: size, fontWeight: weight, height: 1.12, color: Colors.white);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const button = TextStyle(fontFamily: 'Barlow', fontSize: 17, fontWeight: FontWeight.w600);

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: head(40),
      headlineMedium: head(32),
      headlineSmall: head(27),
      titleLarge: head(23, FontWeight.w600),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.45),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 16, height: 1.45),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 14, height: 1.35),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: head(25),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF111113),
      indicatorColor: Palette.gold,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Barlow',
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? Colors.white : Palette.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? Palette.ink : Palette.muted),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: shape, textStyle: button),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: shape,
        textStyle: button,
        foregroundColor: Colors.white,
        side: const BorderSide(color: Palette.muted),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: button),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.line),
      ),
      errorMaxLines: 3,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Palette.card,
      selectedColor: Palette.gold,
      showCheckmark: false,
      side: const BorderSide(color: Palette.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: const TextStyle(fontFamily: 'Barlow', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
      secondaryLabelStyle: const TextStyle(fontFamily: 'Barlow', fontSize: 15, fontWeight: FontWeight.w600, color: Palette.ink),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: Palette.gold,
        selectedForegroundColor: Palette.ink,
        side: const BorderSide(color: Palette.line),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Palette.line, space: 1, thickness: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.white,
      contentTextStyle: TextStyle(fontFamily: 'Barlow', fontSize: 16, color: Palette.ink, fontWeight: FontWeight.w500),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Palette.gold, foregroundColor: Palette.ink),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Palette.card, showDragHandle: true),
    dialogTheme: DialogThemeData(backgroundColor: Palette.card, titleTextStyle: head(24)),
  );
}
