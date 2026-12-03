import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../app/theme/colores.dart';
import '../../../core/ads/ad_helper.dart';
import '../../../core/ads/frecuencia_intersticial.dart';
import '../../../core/audio/sound_helper.dart';
import '../../../core/progreso/progreso_diario.dart';
import '../../../core/storage/game_stats.dart';
import '../../../shared/widgets/hoja_resultado.dart';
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

  BannerAd? _bannerAd;
  bool _bannerCargado = false;
  InterstitialAd? _intersticial;
  VoidCallback? _alCerrarIntersticial;

  bool get _contraIa => _modo == ModoTriqui.contraIa;
  bool get _terminada => _logica.estado != EstadoPartida.enCurso;

  @override
  void initState() {
    super.initState();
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
      final indice =
          _ia.elegirJugada(_logica.tablero, _maquina, _dificultad);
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

    if (ganador != null) {
      HapticFeedback.heavyImpact();
      SoundHelper.playVictory();
      _puntos[ganador] = _puntos[ganador]! + 1;
    } else {
      HapticFeedback.mediumImpact();
      SoundHelper.playDraw();
      _empates++;
    }
    setState(() {});

    final ganoHumano = _contraIa && ganador == _humano;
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
    final progreso = await ProgresoDiario.registrarPartida(victoria: ganoHumano);
    if (!mounted) return;
    _progreso = progreso;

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
    final Color color;
    final Color colorTexto;

    if (ganador == null) {
      titulo = 'Empate';
      subtitulo = 'Nadie cedió ni una casilla';
      icono = Icons.handshake_rounded;
      color = Paleta.ambar;
      colorTexto = Paleta.sobreAmbar;
    } else if (_contraIa && ganador == _humano) {
      titulo = '¡Ganaste!';
      subtitulo = 'Le ganaste a la IA en ${_dificultad.nombre.toLowerCase()}';
      icono = Icons.emoji_events_rounded;
      color = Paleta.fichaX;
      colorTexto = Paleta.sobreCoral;
    } else if (_contraIa) {
      titulo = 'Ganó la IA';
      subtitulo = 'La próxima es tuya';
      icono = Icons.smart_toy_rounded;
      color = Paleta.fichaO;
      colorTexto = Paleta.sobreTurquesa;
    } else {
      titulo = 'Ganó $ganador';
      subtitulo = 'En ${_logica.jugadas} jugadas';
      icono = Icons.emoji_events_rounded;
      color = ganador == 'X' ? Paleta.fichaX : Paleta.fichaO;
      colorTexto = ganador == 'X' ? Paleta.sobreCoral : Paleta.sobreTurquesa;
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
      color: color,
      colorTexto: colorTexto,
      metricas: metricas,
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
      body: SafeArea(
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
                            color: Paleta.fichaX,
                            activo: turno == 'X',
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          child: Column(
                            children: [
                              Text('$_empates',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700)),
                              Text('empates',
                                  style: TextStyle(
                                      fontSize: 11, color: c.textoSuave)),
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
                            color: Paleta.fichaO,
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
                          fontSize: 20, fontWeight: FontWeight.w700),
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
                          child: OutlinedButton.icon(
                            onPressed: _logica.puedeDeshacer && !_iaPensando
                                ? _deshacer
                                : null,
                            icon: const Icon(Icons.undo_rounded),
                            label: const Text('Deshacer'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _terminada
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  onPressed: () =>
                                      _nuevaPartida(alternarInicio: true),
                                  icon: const Icon(Icons.replay_rounded),
                                  label: const Text('Revancha'),
                                )
                              : OutlinedButton.icon(
                                  onPressed: () =>
                                      _nuevaPartida(alternarInicio: false),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Reiniciar'),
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
    );
  }
}

class _TarjetaJugador extends StatelessWidget {
  const _TarjetaJugador({
    required this.simbolo,
    required this.nombre,
    required this.puntos,
    required this.color,
    required this.activo,
  });

  final String simbolo;
  final String nombre;
  final int puntos;
  final Color color;
  final bool activo;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: activo ? color.withValues(alpha: 0.12) : c.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: activo ? color : c.borde, width: 1.5),
      ),
      child: Row(
        children: [
          Text(simbolo,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: c.textoSuave),
            ),
          ),
          Text('$puntos',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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
    final estilo = SegmentedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      selectedBackgroundColor: Paleta.violeta,
      selectedForegroundColor: Paleta.sobreVioleta,
    );

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<ModoTriqui>(
            style: estilo,
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ModoTriqui.contraIa,
                icon: Icon(Icons.smart_toy_outlined),
                label: Text('Contra la IA'),
              ),
              ButtonSegment(
                value: ModoTriqui.dosJugadores,
                icon: Icon(Icons.people_outline_rounded),
                label: Text('2 jugadores'),
              ),
            ],
            selected: {modo},
            onSelectionChanged: (s) => onModo(s.first),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: modo == ModoTriqui.contraIa
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Dificultad>(
                      style: estilo,
                      showSelectedIcon: false,
                      segments: [
                        for (final d in Dificultad.values)
                          ButtonSegment(value: d, label: Text(d.nombre)),
                      ],
                      selected: {dificultad},
                      onSelectionChanged: (s) => onDificultad(s.first),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
