import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/theme/colores.dart';
import '../../core/ads/ad_helper.dart';

// Banner adaptativo de AdMob al pie de la pantalla, a todo el ancho.
// Su espacio se reserva desde el principio (aunque el anuncio tarde o no
// cargue), para que la pantalla no salte y un toque no caiga en otro botón.
class BannerAnuncio extends StatefulWidget {
  const BannerAnuncio({super.key});

  @override
  State<BannerAnuncio> createState() => _BannerAnuncioState();
}

class _BannerAnuncioState extends State<BannerAnuncio> {
  // AdMob da siempre el mismo alto para un mismo ancho y teléfono: se recuerda
  // para reservarlo exacto desde el primer cuadro en las pantallas siguientes
  static double? _altoConocido;
  static int? _anchoConocido;

  BannerAd? _banner;
  bool _cargado = false;
  double? _alto;
  int? _ancho;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AdHelper.disponibles) return;
    final ancho = MediaQuery.sizeOf(context).width.truncate();
    if (ancho == _ancho) return;
    _ancho = ancho;
    if (ancho == _anchoConocido) _alto = _altoConocido;
    _cargar(ancho);
  }

  Future<void> _cargar(int ancho) async {
    final tamano =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(ancho);
    if (!mounted || tamano == null) return;
    _altoConocido = tamano.height.toDouble();
    _anchoConocido = ancho;
    setState(() => _alto = tamano.height.toDouble());

    _banner?.dispose();
    _cargado = false;
    _banner = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: tamano,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _cargado = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Error al cargar el banner: $error');
          ad.dispose();
          if (mounted) setState(() => _banner = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdHelper.disponibles) return const SizedBox.shrink();
    final banner = _banner;
    return Container(
      // Hueco del color de la superficie mientras carga (o si no carga)
      color: context.colores.sombraSuperficie,
      width: double.infinity,
      // Antes de saber el alto exacto se reserva el mínimo de AdMob (50)
      height: _alto ?? 50,
      alignment: Alignment.center,
      child: _cargado && banner != null ? AdWidget(ad: banner) : null,
    );
  }
}
