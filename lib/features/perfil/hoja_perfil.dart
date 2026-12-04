import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/progreso/perfil.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/pieza_3d.dart';

// Hoja para editar el perfil: apodo y avatar. Devuelve el perfil nuevo, o
// null si se cerró sin guardar.
Future<Perfil?> mostrarHojaPerfil(BuildContext context, Perfil actual) {
  return showModalBottomSheet<Perfil>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _HojaPerfil(actual: actual),
  );
}

class _HojaPerfil extends StatefulWidget {
  const _HojaPerfil({required this.actual});

  final Perfil actual;

  @override
  State<_HojaPerfil> createState() => _HojaPerfilState();
}

class _HojaPerfilState extends State<_HojaPerfil> {
  late final TextEditingController _apodo =
      TextEditingController(text: widget.actual.apodo);
  late int _avatar = widget.actual.avatar;

  @override
  void dispose() {
    _apodo.dispose();
    super.dispose();
  }

  void _guardar() {
    Navigator.pop(
      context,
      widget.actual.copyWith(apodo: _apodo.text, avatar: _avatar),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    // Con el teclado abierto, la hoja sube para no quedar tapada
    final teclado = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: teclado),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: AvatarJugador(avatar: _avatar, tamano: 84)),
              const SizedBox(height: 16),
              Text('Tu perfil',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(
                controller: _apodo,
                maxLength: Perfil.largoMaximo,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _guardar(),
                style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 20,
                    fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  labelText: 'Apodo',
                  prefixIcon: Icon(Icons.badge_rounded),
                ),
              ),
              const SizedBox(height: 8),
              Text('Avatar',
                  style: TextStyle(
                      fontFamily: fuenteTitulos,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: c.textoSuave)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < avatares.length; i++)
                    _OpcionAvatar(
                      avatar: i,
                      elegido: i == _avatar,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _avatar = i);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Boton3D(
                texto: 'Guardar',
                icono: Icons.check_rounded,
                tono: Paleta.violeta,
                onPressed: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Avatar de la lista; el elegido lleva un aro blanco
class _OpcionAvatar extends StatelessWidget {
  const _OpcionAvatar({
    required this.avatar,
    required this.elegido,
    required this.onTap,
  });

  final int avatar;
  final bool elegido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: elegido,
      label: 'Avatar ${avatar + 1}',
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: elegido ? context.colores.texto : Colors.transparent,
              width: 3,
            ),
          ),
          child: FittedBox(child: AvatarJugador(avatar: avatar)),
        ),
      ),
    );
  }
}
