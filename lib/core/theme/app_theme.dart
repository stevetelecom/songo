import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Style des grands titres (Fraunces embarquée, servie hors-ligne).
TextStyle styleTitre(double taille) => GoogleFonts.fraunces(
  fontSize: taille,
  fontWeight: FontWeight.w800,
  color: AppColors.texte,
  height: 1.1,
);

/// Thème de l'application (Material 3, police Poppins embarquée).
///
/// [sombre] active le thème sombre ; sinon le thème clair est utilisé.
ThemeData construireTheme({bool sombre = true}) {
  if (!sombre) {
    return _construireThemeClair();
  }
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.foret,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.or,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.or,
          onPrimary: const Color(0xFF2A1704),
          secondary: AppColors.terre,
          surface: AppColors.foret2,
        ),
  );

  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: AppColors.texte,
      displayColor: AppColors.texte,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
  );
}

  ThemeData _construireThemeClair() {
    final base = ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: AppColors.creme,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.or,
            brightness: Brightness.light,
          ).copyWith(
            primary: AppColors.or,
            onPrimary: const Color(0xFF2A1704),
            secondary: AppColors.terre,
            surface: AppColors.creme,
          ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.foret,
        displayColor: AppColors.foret,
      ),
    );
  }
