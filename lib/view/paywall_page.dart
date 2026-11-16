import 'package:flutter/material.dart';
import '../services/publicacion_service.dart';

class PaywallPage extends StatefulWidget {
  final String idPublicacion;
  final String nombreMascota;

  const PaywallPage({
    super.key,
    required this.idPublicacion,
    required this.nombreMascota,
  });

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  bool _procesando = false;

  static const Color turquesa = Color(0xFF20A39E);
  static const Color fondo = Color(0xFFF7F9F6);
  static const Color coral = Color(0xFFFF7A59);

  Future<void> _simularPago() async {
    if (_procesando) return;

    setState(() => _procesando = true);

    try {
      await PublicacionService().activarPremiumSimulado(widget.idPublicacion);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Premium activado por 7 días.')),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo activar Premium: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _procesando = false);
      }
    }
  }

  Widget _beneficio(String texto, {bool premium = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            color: premium ? turquesa : Colors.green,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _tarjetaPlan({
    required bool esPremium,
    required List<Widget> beneficios,
  }) {
    final color = esPremium ? turquesa : const Color(0xFF222222);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: _procesando
            ? null
            : esPremium
            ? _simularPago
            : () => Navigator.of(context).pop(false),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: esPremium ? turquesa : Colors.grey.shade300,
              width: esPremium ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                esPremium ? 'PREMIUM' : 'FREE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: color,
                ),
              ),
              Text(
                esPremium ? '\$99' : '\$0',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                esPremium ? 'UYU · 7 días' : 'Siempre gratuito',
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
              const Divider(height: 22),
              ...beneficios,
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: esPremium ? coral : const Color(0xFFEAF6F3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: _procesando && esPremium
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          esPremium ? 'Elegir Premium' : 'Continuar gratis',
                          style: TextStyle(
                            color: esPremium ? Colors.white : turquesa,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('Destacá tu publicación'),
        backgroundColor: turquesa,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Icon(Icons.campaign_rounded, size: 54, color: turquesa),
            const SizedBox(height: 10),
            const Text(
              '¡Dale más visibilidad!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF444444),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tu publicación de '
              '${widget.nombreMascota.isEmpty ? 'tu mascota' : widget.nombreMascota} '
              'puede llegar a más personas.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _tarjetaPlan(
                    esPremium: false,
                    beneficios: [
                      _beneficio('Publicación normal'),
                      _beneficio('Fotos y descripción'),
                      _beneficio('Aparece en listados y mapa'),
                      _beneficio('La publicación permanece visible'),
                    ],
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _tarjetaPlan(
                    esPremium: true,
                    beneficios: [
                      _beneficio('Todo lo incluido en Free', premium: true),
                      _beneficio('Prioridad en los listados', premium: true),
                      _beneficio('Distintivo Premium', premium: true),
                      _beneficio('Marcador destacado en mapa', premium: true),
                      _beneficio(
                        'Chat privado y avisos de mensajes',
                        premium: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Elegí una de las tarjetas para continuar. '
              'El plan gratuito no tiene costo. Al terminar los 7 días, '
              'la publicación Premium vuelve a Free y permanece visible.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
