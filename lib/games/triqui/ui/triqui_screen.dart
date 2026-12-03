import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para HapticFeedback
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/theme_provider.dart';
import '../../../core/ads/ad_helper.dart';
import '../../../core/audio/sound_helper.dart';
import '../../../core/storage/game_stats.dart';
import '../logica/triqui_logica.dart';

// Pantalla de partida de Triqui (2 jugadores en el mismo dispositivo)
class TriquiScreen extends StatefulWidget {
  const TriquiScreen({super.key});

  @override
  State<TriquiScreen> createState() => _TriquiScreenState();
}

class _TriquiScreenState extends State<TriquiScreen>
    with SingleTickerProviderStateMixin {
  final TriquiLogica _logica = TriquiLogica();

  // Banner Ad
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  // Interstitial Ad
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  // Espera entre el final de la partida y el anuncio; se cancela al reiniciar
  Timer? _temporizadorAnuncio;

  // Mostrar botones después del juego
  bool _mostrarBotonesFinales = false;

  // Animación de la línea ganadora
  late final AnimationController _animationController;
  late final Animation<double> _lineAnimation;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadInterstitialAd();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _lineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  String get _mensaje {
    switch (_logica.estado) {
      case EstadoPartida.victoria:
        return '¡Jugador ${_logica.ganador} gana!';
      case EstadoPartida.empate:
        return '¡Empate!';
      case EstadoPartida.enCurso:
        return 'Turno: ${_logica.jugadorActual}';
    }
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Error al cargar el banner: $error');
          ad.dispose();
          _bannerAd = null;
        },
      ),
    );
    _bannerAd!.load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          // Si la pantalla ya se cerró, el anuncio no se va a usar
          if (!mounted) {
            ad.dispose();
            return;
          }
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              if (!mounted) return;
              _loadInterstitialAd();
              // Mostrar botones después de cerrar el anuncio
              setState(() {
                _mostrarBotonesFinales = true;
              });
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Error al mostrar intersticial: $error');
              ad.dispose();
              _interstitialAd = null;
              if (!mounted) return;
              _loadInterstitialAd();
              setState(() {
                _mostrarBotonesFinales = true;
              });
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Error al cargar intersticial: $error');
          _isInterstitialAdLoaded = false;
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (!mounted) return;
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      _isInterstitialAdLoaded = false;
    } else {
      // Si no hay anuncio, mostrar botones inmediatamente
      setState(() {
        _mostrarBotonesFinales = true;
      });
    }
  }

  @override
  void dispose() {
    _temporizadorAnuncio?.cancel();
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void manejarClick(int index) {
    if (!_logica.jugar(index)) return;

    // Vibración ligera al hacer click
    HapticFeedback.lightImpact();
    SoundHelper.playClick();

    setState(() {});

    switch (_logica.estado) {
      case EstadoPartida.victoria:
        HapticFeedback.heavyImpact();
        _animationController.forward();
        if (_logica.ganador == 'X') {
          GameStats.incrementXWins();
        } else {
          GameStats.incrementOWins();
        }
        SoundHelper.playVictory();
        _programarAnuncio();
        break;
      case EstadoPartida.empate:
        HapticFeedback.mediumImpact();
        GameStats.incrementDraws();
        SoundHelper.playDraw();
        _programarAnuncio();
        break;
      case EstadoPartida.enCurso:
        break;
    }
  }

  // Esperar 1 segundo antes de mostrar el anuncio
  void _programarAnuncio() {
    _temporizadorAnuncio?.cancel();
    _temporizadorAnuncio =
        Timer(const Duration(seconds: 1), _showInterstitialAd);
  }

  void reiniciarJuego() {
    _temporizadorAnuncio?.cancel();
    setState(() {
      _logica.reiniciar();
      _mostrarBotonesFinales = false;
      _animationController.reset();
    });
  }

  void volverAlInicio() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final tablero = _logica.tablero;
    final combinacionGanadora = _logica.combinacionGanadora;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Triqui - 2 Jugadores'),
        centerTitle: true,
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A0E27),
                    Color(0xFF1a1a3e),
                  ],
                ),
              )
            : null,
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mensaje del estado
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      _mensaje,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isDark ? const Color(0xFF00FFFF) : Colors.black,
                        shadows: isDark
                            ? const [
                                Shadow(
                                  blurRadius: 10,
                                  color: Color(0xFF00FFFF),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),

                  // Tablero
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: 9,
                        itemBuilder: (context, index) {
                          // ¿Esta celda es parte de la combinación ganadora?
                          final esGanadora =
                              combinacionGanadora?.contains(index) ?? false;

                          return AnimatedBuilder(
                            animation: _lineAnimation,
                            builder: (context, child) {
                              final progreso = _lineAnimation.value;
                              return GestureDetector(
                                onTap: () => manejarClick(index),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: esGanadora
                                        ? (isDark
                                            ? const Color(0xFFFFD700)
                                                .withValues(
                                                    alpha:
                                                        0.3 + progreso * 0.3)
                                            : Colors.yellow.withValues(
                                                alpha: 0.3 + progreso * 0.3))
                                        : (isDark
                                            ? const Color(0xFF1a1a3e)
                                            : Colors.white),
                                    border: Border.all(
                                      color: esGanadora
                                          ? (isDark
                                              ? const Color(0xFFFFD700)
                                              : Colors.orange)
                                          : (isDark
                                              ? const Color(0xFF00FFFF)
                                              : Colors.black),
                                      width: esGanadora ? 3 : 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: esGanadora
                                        ? [
                                            BoxShadow(
                                              color: (isDark
                                                      ? const Color(0xFFFFD700)
                                                      : Colors.orange)
                                                  .withValues(
                                                      alpha: 0.5 * progreso),
                                              blurRadius: 20,
                                              spreadRadius: 5,
                                            ),
                                          ]
                                        : (isDark
                                            ? [
                                                BoxShadow(
                                                  color: const Color(0xFF00FFFF)
                                                      .withValues(alpha: 0.3),
                                                  blurRadius: 8,
                                                ),
                                              ]
                                            : null),
                                  ),
                                  child: Center(
                                    child: Text(
                                      tablero[index],
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                        color: tablero[index] == 'X'
                                            ? (isDark
                                                ? const Color(0xFFFF006E)
                                                : Colors.red)
                                            : (isDark
                                                ? const Color(0xFF00FFFF)
                                                : Colors.blue),
                                        shadows: isDark && tablero[index] != ''
                                            ? [
                                                Shadow(
                                                  blurRadius: 15,
                                                  color: tablero[index] == 'X'
                                                      ? const Color(0xFFFF006E)
                                                      : const Color(0xFF00FFFF),
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // Botones después del juego
                  if (_mostrarBotonesFinales)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: reiniciarJuego,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reiniciar'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 30, vertical: 15),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: volverAlInicio,
                            icon: const Icon(Icons.home),
                            label: const Text('Inicio'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 30, vertical: 15),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Botón de reiniciar normal (cuando el juego está activo)
                  if (!_mostrarBotonesFinales)
                    ElevatedButton(
                      onPressed: reiniciarJuego,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 15),
                      ),
                      child: const Text(
                        'Reiniciar Juego',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                ],
              ),
            ),

            // Banner Ad
            if (_isBannerAdLoaded && _bannerAd != null)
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
