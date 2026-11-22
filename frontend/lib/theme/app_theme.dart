import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  const AppColors._();

  static const primary = Color(0xFF006B3F);
  static const primaryDark = Color(0xFF003D29);
  static const primarySoft = Color(0xFFE8F4EE);
  static const ink = Color(0xFF1F2F28);
  static const muted = Color(0xFF647169);
  static const border = Color(0xFFD7E3DC);
  static const surface = Color(0xFFF5F8F6);
  static const accent = Color(0xFFFFC400);
}

class AppThemeController extends ChangeNotifier {
  static const _storageKey = 'locaja_cor_primaria';
  Color _primary = AppColors.primary;

  Color get primary => _primary;

  Future<void> carregar() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getInt(_storageKey);
    if (value == null) return;
    _primary = Color(value);
    notifyListeners();
  }

  Future<void> definir(Color color) async {
    _primary = color;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_storageKey, color.toARGB32());
  }
}

final appThemeController = AppThemeController();

ThemeData buildAppTheme([Color primary = AppColors.primary]) {
  // Branco puro não oferece contraste suficiente como cor de ação; nesse
  // caso usamos cinza escuro nos controles, mantendo o tema visual branco.
  final actionColor = primary == Colors.white ? const Color(0xFF303030) : primary;
  final base = ThemeData.light(useMaterial3: true);

  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: actionColor,
      primary: actionColor,
      secondary: actionColor.withAlpha(34),
      tertiary: AppColors.accent,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: primary == Colors.white
        ? Colors.white
        : AppColors.surface,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(color: Colors.white),
      insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      showCloseIcon: true,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: actionColor, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}
