import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../app/theme/colores.dart';
import '../../../app/theme/tema_app.dart';
import '../../../core/ads/ad_helper.dart';
import '../../../core/ads/frecuencia_intersticial.dart';
import '../../../core/audio/sound_helper.dart';
import '../../../core/progreso/jugador.dart';
import '../../../core/progreso/progreso_diario.dart';
import '../../../core/progreso/progreso_jugador.dart';
import '../../../core/storage/game_stats.dart';
import '../../../shared/widgets/celebracion.dart';
import '../../../shared/widgets/fondo_juguete.dart';
import '../../../shared/widgets/hoja_resultado.dart';
import '../../../shared/widgets/pieza_3d.dart';
import '../../../shared/widgets/selector_juguete.dart';
import '../logica/experiencia_triqui.dart';
import '../logica/triqui_ia.dart';
import '../logica/triqui_logica.dart';
import 'tablero_triqui.dart';

enum ModoTriqui { contraIa, dosJugadores }

// Pantalla de partida de Triqui: 1 vs 1 en el mismo teléfono o contra la IA.
// En modo IA la persona juega con X y la IA con O.
class TriquiScreen extends StatefulWidget {
  const TriquiScreen({super.key});

  @override
  State<TriquiScreen> createState() => _TriquiScreenState();
}

class _TriquiScreenState extends State<TriquiScreen> {
  static const _humano = 'X';
  static const _maquina = 'O';

  final TriquiLogica _logica = TriquiLogica();
  final TriquiIA _ia = TriquiIA();

  ModoTriqui _modo = ModoTriqui.contraIa;
  Dificultad _dificultad = Dificultad.normal;
  String _empieza = 'X';

  // Marcador de esta sesión
  final Map<String, int> _puntos = {'X': 0, 'O': 0};
  int _empates = 0;

  bool _iaPensando = false;
  Timer? _temporizadorIa;
  Timer? _temporizadorFin;
  EstadoProgreso _progreso = const EstadoProgreso();
  // La última partida completó el reto del día (para celebrarlo en el resultado)
  bool _retoRecienCompletado = false;
  // Experiencia, nivel y monedas que dejó la última partida
  RecompensaPartida? _recompensa;

  BannerAd? _bannerAd;
  bool _bannerCargado = false;
  InterstitialAd? _intersticial;
  VoidCallback? _alCerrarIntersticial;

  bool get _contraIa => _modo == ModoTriqui.contraIa;
  bool get _terminada => _logica.estado != EstadoPartida.enCurso;

  @override
  void initState() {
    super.initState();
    _cargarProgreso();
    if (AdHelper.disponibles) {
      _cargarBanner();
      _cargarIntersticial();
    }
  }

  @override
  void dispose() {
    _temporizadorIa?.cancel();
    _temporizadorFin?.cancel();
    _bannerAd?.dispose();
    _intersticial?.dispose();
    super.dispose();
  }

  Future<void> _cargarProgreso() async {
    final progreso = await ProgresoDiario.cargar();
    if (mounted) _progreso = progreso;
  }

  // ---------- Partida ----------

  void _tocarCasilla(int indice) {
    if (_iaPensando || _terminada) return;
    if (_contraIa && _logica.jugadorActual != _humano) return;
    _jugar(indice);
  }

  void _jugar(int indice) {
    if (!_logica.jugar(indice)) return;
    HapticFeedback.lightImpact();
    SoundHelper.playClick();
    setState(() {});

    if (_terminada) {
      _terminarPartida();
    } else if (_contraIa && _logica.jugadorActual == _maquina) {
      _turnoIa();
    }
  }

  void _turnoIa() {
    setState(() => _iaPensando = true);
    _temporizadorIa?.cancel();
    _temporizadorIa = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final indice = _ia.elegirJugada(_logica.tablero, _maquina, _dificultad);
      setState(() => _iaPensando = false);
      _jugar(indice);
    });
  }

  void _deshacer() {
    if (!_logica.puedeDeshacer || _iaPensando) return;
    _logica.deshacer();
    if (_contraIa && _logica.jugadorActual == _maquina) {
      // Deshacer también la jugada de la IA para volver al turno de la persona
      if (_logica.puedeDeshacer) {
        _logica.deshacer();
      } else {
        setState(() {});
        _turnoIa();
        return;
      }
    }
    HapticFeedback.selectionClick();
    setState(() {});
  }

  void _nuevaPartida({required bool alternarInicio}) {
    _temporizadorIa?.cancel();
    _temporizadorFin?.cancel();
    if (alternarInicio) _empieza = TriquiLogica.rival(_empieza);
    setState(() {
      _logica.reiniciar(empieza: _empieza);
      _iaPensando = false;
    });
    if (_contraIa && _empieza == _maquina) _turnoIa();
  }

  void _cambiarModo(ModoTriqui modo) {
    if (modo == _modo) return;
    _modo = modo;
    _reiniciarMarcador();
  }

  void _cambiarDificultad(Dificultad dificultad) {
    if (dificultad == _dificultad) return;
    _dificultad = dificultad;
    _reiniciarMarcador();
  }

  void _reiniciarMarcador() {
    _puntos.updateAll((_, __) => 0);
    _empates = 0;
    _empieza = 'X';
    _nuevaPartida(alternarInicio: false);
  }

  Future<void> _terminarPartida() async {
    final ganador = _logica.ganador;

    final ganoHumano = _contraIa && ganador == _humano;
    // Se celebra cuando gana una persona; si gana la IA, solo vibra
    final celebrar = ganador != null && (!_contraIa || ganoHumano);

    if (ganador != null) {
      if (!celebrar) HapticFeedback.heavyImpact();
      SoundHelper.playVictory();
      _puntos[ganador] = _puntos[ganador]! + 1;
    } else {
      HapticFeedback.mediumImpact();
      SoundHelper.playDraw();
      _empates++;
    }
    setState(() {});

    if (_contraIa) {
      GameStats.registrarContraIa(
        ganador == null
            ? ResultadoIa.empate
            : (ganoHumano ? ResultadoIa.victoria : ResultadoIa.derrota),
      );
    } else {
      GameStats.registrarDosJugadores(ganador);
    }
    final mostrarAnuncio = FrecuenciaIntersticial.registrarPartida();
    final ahora = DateTime.now();
    final retoAntes = _progreso.retoCompletado(ahora);
    final progreso =
        await ProgresoDiario.registrarPartida(victoria: ganoHumano);
    if (!mounted) return;
    _progreso = progreso;
    _retoRecienCompletado = !retoAntes && progreso.retoCompletado(ahora);

    final xp = experienciaTriqui(
      contraIa: _contraIa,
      dificultad: _dificultad,
      resultado: ganador == null
          ? ResultadoTriqui.empate
          : (!_contraIa || ganoHumano
              ? ResultadoTriqui.victoria
              : ResultadoTriqui.derrota),
    );
    final (_, recompensa) = await ProgresoJugador.registrarPartida(
        xp: xp, retoCompletado: _retoRecienCompletado);
    if (!mounted) return;
    _recompensa = recompensa;

    // Subir de nivel se celebra aunque haya ganado la IA
    final grande = _retoRecienCompletado || recompensa.subioNivel;
    if (celebrar || recompensa.subioNivel) {
      Celebracion.mostrar(context, grande: grande);
    }

    // Dejar ver la jugada final antes de mostrar el resultado
    _temporizadorFin?.cancel();
    _temporizadorFin = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (mostrarAnuncio && _intersticial != null) {
        _mostrarIntersticial(alCerrar: _mostrarResultado);
      } else {
        _mostrarResultado();
      }
    });
  }

  Future<void> _mostrarResultado() async {
    if (!mounted || !_terminada) return;
    final ganador = _logica.ganador;
    final ahora = DateTime.now();

    final String titulo;
    final String subtitulo;
    final IconData icono;
    final Tono tono;

    if (ganador == null) {
      titulo = 'Empate';
      subtitulo = 'Nadie cedió ni una casilla';
      icono = Icons.handshake_rounded;
      tono = Paleta.ambar;
    } else if (_contraIa && ganador == _humano) {
      titulo = '¡Ganaste!';
      subtitulo = 'Le ganaste a la IA en ${_dificultad.nombre.toLowerCase()}';
      icono = Icons.emoji_events_rounded;
      tono = Paleta.fichaX;
    } else if (_contraIa) {
      titulo = 'Ganó la IA';
      subtitulo = 'La próxima es tuya';
      icono = Icons.smart_toy_rounded;
      tono = Paleta.fichaO;
    } else {
      titulo = 'Ganó $ganador';
      subtitulo = 'En ${_logica.jugadas} jugadas';
      icono = Icons.emoji_events_rounded;
      tono = ganador == 'X' ? Paleta.fichaX : Paleta.fichaO;
    }

    final metricas = _contraIa
        ? [
            ('Racha', '${_progreso.rachaVigente(ahora)}'),
            (
              'Reto',
              '${_progreso.victoriasRetoHoy(ahora)}/${EstadoProgreso.metaReto}'
            ),
            ('Marcador', '${_puntos['X']}-${_puntos['O']}'),
          ]
        : [
            ('X', '${_puntos['X']}'),
            ('O', '${_puntos['O']}'),
            ('Empates', '$_empates'),
          ];

    final accion = await mostrarHojaResultado(
      context,
      titulo: titulo,
      subtitulo: subtitulo,
      icono: icono,
      tono: tono,
      metricas: metricas,
      celebrar: ganador != null && !(_contraIa && ganador == _maquina),
      experiencia: _recompensa?.xp,
      logros: _logros(),
    );
    if (!mounted) return;
    switch (accion) {
      case AccionResultado.revancha:
        _nuevaPartida(alternarInicio: true);
      case AccionResultado.salir:
        Navigator.pop(context);
      case null:
        break; // Cerró la hoja: se queda viendo el tablero
    }
  }

  // Insignias de la hoja de resultado: nivel nuevo y reto completado
  List<String> _logros() {
    final r = _recompensa;
    return [
      if (r != null && r.subioNivel)
        '¡Nivel ${r.nivelDespues}! +${r.monedasNivel} monedas',
      if (_retoRecienCompletado)
        '¡Reto del día completado! +$monedasReto monedas',
    ];
  }

  // ---------- Anuncios ----------

  void _cargarBanner() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _bannerCargado = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Error al cargar el banner: $error');
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  void _cargarIntersticial() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          _intersticial = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => _alTerminarIntersticial(ad),
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Error al mostrar intersticial: $error');
              _alTerminarIntersticial(ad);
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Error al cargar intersticial: $error');
        },
      ),
    );
  }

  void _mostrarIntersticial({required VoidCallback alCerrar}) {
    _alCerrarIntersticial = alCerrar;
    _intersticial!.show();
    _intersticial = null;
  }

  void _alTerminarIntersticial(InterstitialAd ad) {
    ad.dispose();
    if (!mounted) return;
    _cargarIntersticial();
    final alCerrar = _alCerrarIntersticial;
    _alCerrarIntersticial = null;
    alCerrar?.call();
  }

  // ---------- Interfaz ----------

  String get _textoEstado {
    switch (_logica.estado) {
      case EstadoPartida.victoria:
        if (!_contraIa) return 'Ganó ${_logica.ganador}';
        return _logica.ganador == _humano ? '¡Ganaste!' : 'Ganó la IA';
      case EstadoPartida.empate:
        return 'Empate';
      case EstadoPartida.enCurso:
        if (!_contraIa) return 'Turno de ${_logica.jugadorActual}';
        return _logica.jugadorActual == _humano
            ? 'Tu turno'
            : 'La IA está pensando…';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final turno = _terminada ? null : _logica.jugadorActual;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Triqui'),
        actions: [
          IconButton(
            tooltip: SoundHelper.activo ? 'Silenciar' : 'Activar sonido',
            icon: Icon(SoundHelper.activo
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded),
            onPressed: () async {
              await SoundHelper.cambiarActivo(!SoundHelper.activo);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: FondoJuguete(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: _TarjetaJugador(
                              simbolo: 'X',
                              nombre: _contraIa ? 'Tú' : 'Jugador X',
                              puntos: _puntos['X']!,
                              tono: Paleta.fichaX,
                              activo: turno == 'X',
                            ),
                          ),
                          SizedBox(
                            width: 64,
                            child: Column(
                              children: [
                                Text('$_empates',
                                    style: const TextStyle(
                                        fontFamily: fuenteTitulos,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700)),
                                Text('empates',
                                    style: TextStyle(
                                        fontSize: 12, color: c.textoSuave)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _TarjetaJugador(
                              simbolo: 'O',
                              nombre: _contraIa
                                  ? 'IA · ${_dificultad.nombre}'
                                  : 'Jugador O',
                              puntos: _puntos['O']!,
                              tono: Paleta.fichaO,
                              activo: turno == 'O',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Sin AnimatedSwitcher: con jugadas rápidas el mismo texto
                      // volvía antes de terminar la transición (claves duplicadas)
                      Text(
                        _textoEstado,
                        style: const TextStyle(
                            fontFamily: fuenteTitulos,
                            fontSize: 26,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: TableroTriqui(
                                tablero: _logica.tablero,
                                combinacionGanadora:
                                    _logica.combinacionGanadora,
                                terminada: _terminada,
                                onTocar: _tocarCasilla,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _SelectorModo(
                        modo: _modo,
                        dificultad: _dificultad,
                        onModo: _cambiarModo,
                        onDificultad: _cambiarDificultad,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Boton3D(
                              texto: 'Deshacer',
                              icono: Icons.undo_rounded,
                              alto: 50,
                              onPressed: _logica.puedeDeshacer && !_iaPensando
                                  ? _deshacer
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _terminada
                                ? Boton3D(
                                    texto: 'Revancha',
                                    icono: Icons.replay_rounded,
                                    alto: 50,
                                    tono: Paleta.violeta,
                                    onPressed: () =>
                                        _nuevaPartida(alternarInicio: true),
                                  )
                                : Boton3D(
                                    texto: 'Reiniciar',
                                    icono: Icons.refresh_rounded,
                                    alto: 50,
                                    onPressed: () =>
                                        _nuevaPartida(alternarInicio: false),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (_bannerCargado && _bannerAd != null)
                SizedBox(
                  height: _bannerAd!.size.height.toDouble(),
                  width: _bannerAd!.size.width.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaJugador extends StatelessWidget {
  const _TarjetaJugador({
    required this.simbolo,
    required this.nombre,
    required this.puntos,
    required this.tono,
    required this.activo,
  });

  final String simbolo;
  final String nombre;
  final int puntos;
  final Tono tono;
  final bool activo;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    // Quien tiene el turno se ve del color de su ficha
    final fondo = activo ? tono : c.plano;
    final colorSimbolo = activo ? tono.sobre : tono.color;
    final colorNombre =
        activo ? tono.sobre.withValues(alpha: 0.85) : c.textoSuave;

    return Pieza3D(
      tono: fondo,
      radio: 18,
      profundidad: 4,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Text(simbolo,
              style: TextStyle(
                  fontFamily: fuenteTitulos,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: colorSimbolo)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: colorNombre),
            ),
          ),
          Text('$puntos',
              style: const TextStyle(
                  fontFamily: fuenteTitulos,
                  fontSize: 24,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SelectorModo extends StatelessWidget {
  const _SelectorModo({
    required this.modo,
    required this.dificultad,
    required this.onModo,
    required this.onDificultad,
  });

  final ModoTriqui modo;
  final Dificultad dificultad;
  final ValueChanged<ModoTriqui> onModo;
  final ValueChanged<Dificultad> onDificultad;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SelectorJuguete<ModoTriqui>(
          valor: modo,
          onCambio: onModo,
          opciones: const [
            OpcionSelector(ModoTriqui.contraIa, 'Contra la IA',
                icono: Icons.smart_toy_rounded),
            OpcionSelector(ModoTriqui.dosJugadores, '2 jugadores',
                icono: Icons.people_rounded),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: modo == ModoTriqui.contraIa
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SelectorJuguete<Dificultad>(
                    valor: dificultad,
                    onCambio: onDificultad,
                    tono: Paleta.turquesa,
                    opciones: [
                      for (final d in Dificultad.values)
                        OpcionSelector(d, d.nombre),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
