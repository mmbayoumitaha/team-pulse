import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class AppTheme {
  const AppTheme._();

  /// Builds the theme for one palette. Every colour comes from the palette, so
  /// switching between light and dark changes the whole app at once.
  static ThemeData of(AppPalette palette) {
    final scheme = ColorScheme(
      brightness: palette.brightness,
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.approved,
      onSecondary: palette.onAccent,
      error: palette.rejected,
      onError: palette.text,
      surface: palette.surface,
      onSurface: palette.text,
      surfaceContainerHighest: palette.surfaceRaised,
      onSurfaceVariant: palette.textMuted,
      outline: palette.border,
      outlineVariant: palette.borderStrong,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      extensions: [palette],
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      fontFamily: TypeScale.family,
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displaySmall: TypeScale.display,
        headlineSmall: TypeScale.titleLarge,
        titleMedium: TypeScale.title,
        titleSmall: TypeScale.title,
        bodyMedium: TypeScale.body,
        bodySmall: TypeScale.bodySmall,
        labelLarge: TypeScale.label,
        labelMedium: TypeScale.label,
        labelSmall: TypeScale.label,
      ).apply(bodyColor: palette.text, displayColor: palette.text),
      dividerColor: palette.border,
      iconTheme: IconThemeData(color: palette.textMuted, size: 20),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceRaised,
        contentTextStyle: TypeScale.bodySmall.copyWith(color: palette.text),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TypeScale.title.copyWith(color: palette.text),
        contentTextStyle: TypeScale.bodySmall.copyWith(color: palette.text),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: palette.borderStrong,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        textStyle: TypeScale.bodySmall.copyWith(color: palette.text),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        extendedTextStyle: TypeScale.label.copyWith(
          fontSize: TypeScale.button.fontSize,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
        linearTrackColor: palette.border,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData dark() => of(Palettes.forestSageDark);
}
