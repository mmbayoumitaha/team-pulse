import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF5B7CFA);

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F1116),
    );
  }
}
