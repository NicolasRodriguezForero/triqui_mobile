import 'package:flutter/material.dart';

import 'colores.dart';

// Fuente redondeada para títulos, números y botones (assets/fonts, licencia OFL).
// El texto corrido usa la fuente del sistema, que se lee mejor en tamaños chicos.
const fuenteTitulos = 'Fredoka';

// Construye el tema único de la app: estilo "Juguete 3D" sobre fondo morado.
ThemeData construirTema() {
  const c = ColoresApp.morado;

  final esquema = ColorScheme(
    brightness: Brightness.dark,
    primary: Paleta.violeta.color,
    onPrimary: Paleta.violeta.sobre,
    secondary: Paleta.coral.color,
    onSecondary: Paleta.coral.sobre,
    tertiary: Paleta.turquesa.color,
    onTertiary: Paleta.turquesa.sobre,
    error: Paleta.coral.color,
    onError: Paleta.coral.sobre,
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
    brightness: Brightness.dark,
    colorScheme: esquema,
  );

  final textos = base.textTheme.apply(
    bodyColor: c.texto,
    displayColor: c.texto,
  );

  TextStyle? redonda(TextStyle? estilo, FontWeight peso) =>
      estilo?.copyWith(fontFamily: fuenteTitulos, fontWeight: peso);

  return base.copyWith(
    scaffoldBackgroundColor: c.fondo,
    extensions: const [c],
    textTheme: textos.copyWith(
      displayLarge: redonda(textos.displayLarge, FontWeight.w700),
      displayMedium: redonda(textos.displayMedium, FontWeight.w700),
      displaySmall: redonda(textos.displaySmall, FontWeight.w700),
      headlineLarge: redonda(textos.headlineLarge, FontWeight.w700),
      headlineMedium: redonda(textos.headlineMedium, FontWeight.w700),
      headlineSmall: redonda(textos.headlineSmall, FontWeight.w700),
      titleLarge: redonda(textos.titleLarge, FontWeight.w600),
      titleMedium: redonda(textos.titleMedium, FontWeight.w600),
      titleSmall: redonda(textos.titleSmall, FontWeight.w600),
      labelLarge: redonda(textos.labelLarge, FontWeight.w600),
      labelMedium: redonda(textos.labelMedium, FontWeight.w500),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: c.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: fuenteTitulos,
        color: c.texto,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.superficie,
      indicatorColor: Paleta.violeta.color,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: estados.contains(WidgetState.selected)
              ? Paleta.violeta.sobre
              : c.textoSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => TextStyle(
          fontFamily: fuenteTitulos,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color:
              estados.contains(WidgetState.selected) ? c.texto : c.textoSuave,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.borde,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: TextStyle(
        fontFamily: fuenteTitulos,
        color: c.texto,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.texto,
        textStyle: const TextStyle(
            fontFamily: fuenteTitulos,
            fontSize: 16,
            fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.superficieAlta,
      contentTextStyle: TextStyle(
          fontFamily: fuenteTitulos,
          color: c.texto,
          fontSize: 15,
          fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected)
            ? Colors.white
            : c.textoSuave,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected)
            ? Paleta.turquesa.color
            : c.fondo,
      ),
      trackOutlineColor: WidgetStateProperty.all(c.borde),
    ),
    dividerTheme: DividerThemeData(color: c.borde, thickness: 1),
    // Campos de texto hundidos, como la canaleta del selector
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.sombraSuperficie,
      prefixIconColor: c.textoSuave,
      labelStyle: TextStyle(color: c.textoSuave),
      floatingLabelStyle: TextStyle(color: Paleta.turquesa.color),
      counterStyle: TextStyle(color: c.textoSuave),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Paleta.turquesa.color, width: 2),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Paleta.turquesa.color,
      selectionHandleColor: Paleta.turquesa.color,
      selectionColor: Paleta.turquesa.color.withValues(alpha: 0.35),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.superficieAlta,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: TextStyle(color: c.texto),
    ),
  );
}
