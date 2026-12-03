import 'package:flutter/material.dart';

import 'colores.dart';

// Construye el tema de la app (claro u oscuro) a partir de los colores.
ThemeData construirTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;
  final c = oscuro ? ColoresApp.oscuro : ColoresApp.claro;

  final esquema = ColorScheme(
    brightness: brillo,
    primary: Paleta.violeta,
    onPrimary: Paleta.sobreVioleta,
    secondary: Paleta.coral,
    onSecondary: Paleta.sobreCoral,
    tertiary: Paleta.turquesa,
    onTertiary: Paleta.sobreTurquesa,
    error: const Color(0xFFEF4444),
    onError: Colors.white,
    surface: c.fondo,
    onSurface: c.texto,
    onSurfaceVariant: c.textoSuave,
    surfaceContainer: c.superficie,
    surfaceContainerHigh: c.superficieAlta,
    outline: c.borde,
    outlineVariant: c.borde,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
  );

  final textos = base.textTheme.apply(
    bodyColor: c.texto,
    displayColor: c.texto,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.fondo,
    extensions: [c],
    textTheme: textos.copyWith(
      headlineMedium: textos.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      titleLarge: textos.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: textos.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.fondo,
      foregroundColor: c.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: textos.titleMedium?.copyWith(
        color: c.texto,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.superficie,
      indicatorColor: Paleta.violeta.withValues(alpha: 0.22),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: estados.contains(WidgetState.selected)
              ? c.texto
              : c.textoSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => textos.labelMedium?.copyWith(
          color: estados.contains(WidgetState.selected)
              ? c.texto
              : c.textoSuave,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textos.labelLarge
            ?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: c.texto,
        side: BorderSide(color: c.borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textos.labelLarge
            ?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.borde,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.superficieAlta,
      contentTextStyle: TextStyle(color: c.texto),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected)
            ? Paleta.sobreVioleta
            : c.textoSuave,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected)
            ? Paleta.violeta
            : c.superficieAlta,
      ),
    ),
    dividerTheme: DividerThemeData(color: c.borde, thickness: 1),
  );
}
