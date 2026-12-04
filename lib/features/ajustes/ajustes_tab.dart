import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/audio/sound_helper.dart';
import '../../shared/widgets/pieza_3d.dart';

// Pestaña de ajustes. La app tiene un solo tema, así que solo queda el sonido.
class AjustesTab extends StatefulWidget {
  const AjustesTab({super.key});

  @override
  State<AjustesTab> createState() => _AjustesTabState();
}

class _AjustesTabState extends State<AjustesTab> {
  @override
  Widget build(BuildContext context) {
    final c = context.colores;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('Ajustes', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        Pieza3D(
          tono: c.plano,
          radio: 22,
          // Material transparente para que el efecto al tocar se vea sobre la tarjeta
          child: Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              secondary: Icon(Icons.volume_up_rounded, color: c.texto),
              title: const Text(
                'Sonido',
                style: TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
              value: SoundHelper.activo,
              onChanged: (valor) async {
                await SoundHelper.cambiarActivo(valor);
                if (mounted) setState(() {});
              },
            ),
          ),
        ),
      ],
    );
  }
}
