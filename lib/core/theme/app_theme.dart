import 'package:flutter/material.dart';

/// App theme (Material 3) — the single place for colors and typography.
abstract final class AppTheme {
  /// Light theme used by the root `App` widget (docs/architecture.md § 2).
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    fontFamily: 'SpaceGreatest',
  );
}
