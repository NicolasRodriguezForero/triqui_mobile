import 'triqui_ia.dart';

// Resultado de una partida de Triqui desde el punto de vista del jugador
enum ResultadoTriqui { victoria, empate, derrota }

// Experiencia que da una partida de Triqui.
// Contra la IA, ganar da más cuanto más difícil; empatar y perder dan algo
// para premiar el intento. En 2 jugadores da poco y siempre lo mismo, para
// que no se pueda subir de nivel jugando contra uno mismo.
int experienciaTriqui({
  required bool contraIa,
  required ResultadoTriqui resultado,
  Dificultad dificultad = Dificultad.normal,
}) {
  if (!contraIa) return 10;
  return switch (resultado) {
    ResultadoTriqui.victoria => switch (dificultad) {
        Dificultad.facil => 20,
        Dificultad.normal => 30,
        Dificultad.dificil => 50,
      },
    ResultadoTriqui.empate => 15,
    ResultadoTriqui.derrota => 10,
  };
}
