import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/theme_provider.dart';
import '../../core/audio/sound_helper.dart';

// Pestaña de ajustes: tema y sonido
class AjustesTab extends StatefulWidget {
  const AjustesTab({super.key});

  @override
  State<AjustesTab> createState() => _AjustesTabState();
}

class _AjustesTabState extends State<AjustesTab> {
  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    final c = context.colores;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('Ajustes', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        // Material (y no Container) para que se vea el efecto al tocar cada opción
        Material(
          color: c.superficie,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: c.borde),
          ),
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_rounded),
                title: const Text('Modo oscuro'),
                value: tema.isDarkMode,
                onChanged: (_) => tema.toggleTheme(),
              ),
              Divider(height: 1, indent: 16, endIndent: 16, color: c.borde),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_rounded),
                title: const Text('Sonido'),
                value: SoundHelper.activo,
                onChanged: (valor) async {
                  await SoundHelper.cambiarActivo(valor);
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
