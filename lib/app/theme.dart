import 'package:flutter/material.dart';

import '../domain/models/enums.dart';

/// Uygulama teması: füme/antrasit yüzeyler, açık gri zemin, bordo vurgu.
class AppTheme {
  static const Color bordo = Color(0xFF7A1F2B);
  static const Color bordoLight = Color(0xFFE58A96);
  static const Color anthracite = Color(0xFF2B2D31);

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: bordo,
      brightness: Brightness.light,
    ).copyWith(
      primary: bordo,
      onPrimary: Colors.white,
      secondary: anthracite,
      onSecondary: Colors.white,
      surface: const Color(0xFFF2F3F5),
      onSurface: const Color(0xFF1C1D20),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFAFAFB),
      surfaceContainer: const Color(0xFFE9EAED),
      surfaceContainerHigh: const Color(0xFFE1E2E6),
      surfaceContainerHighest: const Color(0xFFD8DADF),
      onSurfaceVariant: const Color(0xFF4A4D55),
      outline: const Color(0xFF8A8D96),
      outlineVariant: const Color(0xFFC9CBD1),
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: bordo,
      brightness: Brightness.dark,
    ).copyWith(
      primary: bordoLight,
      onPrimary: const Color(0xFF3A0810),
      secondary: const Color(0xFFC9CBD1),
      surface: const Color(0xFF1E1F22),
      onSurface: const Color(0xFFE8E9EC),
      surfaceContainerLowest: const Color(0xFF17181A),
      surfaceContainerLow: const Color(0xFF232427),
      surfaceContainer: anthracite,
      surfaceContainerHigh: const Color(0xFF34363B),
      surfaceContainerHighest: const Color(0xFF3E4046),
      onSurfaceVariant: const Color(0xFFB9BCC4),
      outline: const Color(0xFF8A8D96),
      outlineVariant: const Color(0xFF44474E),
    ),
  );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.brightness == Brightness.light
          ? anthracite
          : scheme.surfaceContainerLowest,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      isDense: true,
    ),
    visualDensity: VisualDensity.standard,
  );
}

/// Risk seviyelerinin görsel dili. Bilgi yalnızca renkle verilmez: her
/// seviyenin ayrı bir simgesi vardır ve arayüzde metinle birlikte gösterilir.
class RiskStyle {
  const RiskStyle(this.color, this.icon);

  final Color color;
  final IconData icon;

  static RiskStyle of(RiskLevel level) => switch (level) {
    RiskLevel.none => const RiskStyle(Color(0xFF2E7D32), Icons.check_circle),
    RiskLevel.low => const RiskStyle(Color(0xFF558B2F), Icons.info),
    RiskLevel.medium => const RiskStyle(
      Color(0xFFF2A900),
      Icons.warning_amber_rounded,
    ),
    RiskLevel.high => const RiskStyle(Color(0xFFE65100), Icons.report),
    RiskLevel.critical => const RiskStyle(Color(0xFFD32F2F), Icons.dangerous),
    RiskLevel.insufficientData => const RiskStyle(
      Color(0xFF607D8B),
      Icons.help_outline,
    ),
    RiskLevel.sensorFault => const RiskStyle(
      Color(0xFF8E24AA),
      Icons.sensors_off,
    ),
  };

  /// [color] üzerinde okunabilir yazı rengi.
  Color get onColor =>
      color.computeLuminance() > 0.45 ? Colors.black : Colors.white;
}
