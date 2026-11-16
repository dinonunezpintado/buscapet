import 'package:flutter/material.dart';

import '../services/notificaciones_service.dart';
import '../viewmodel/autenticacion_view_model.dart';
import 'inicio_page.dart';
import 'registro_page.dart';
import 'terminos_condiciones_page.dart';
import 'politica_privacidad_page.dart';

class AutenticacionPage extends StatefulWidget {
  const AutenticacionPage({super.key});

  @override
  State<AutenticacionPage> createState() => _AutenticacionPageState();
}

class _AutenticacionPageState extends State<AutenticacionPage> {
  final AutenticacionViewModel _viewModel = AutenticacionViewModel();
  final NotificacionesService _notificacionesService = NotificacionesService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  bool _aceptoDocumentosGoogle = false;

  @override
  void dispose() {
    _emailController.dispose();
    _contrasenaController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _continuarAlInicio() async {
    // El resumen es informativo: si Firestore no responde, el usuario
    // igualmente puede entrar a BUSCAPET.
    try {
      final resumen = await _notificacionesService.obtenerResumen();

      if (!mounted) return;

      if (resumen.tieneNovedades) {
        final partes = <String>[];

        if (resumen.avisosNuevos > 0) {
          partes.add(
            '${resumen.avisosNuevos} '
            '${resumen.avisosNuevos == 1 ? 'aviso nuevo' : 'avisos nuevos'}',
          );
        }

        if (resumen.mensajesNoLeidos > 0) {
          partes.add(
            '${resumen.mensajesNoLeidos} '
            '${resumen.mensajesNoLeidos == 1 ? 'mensaje sin leer' : 'mensajes sin leer'}',
          );
        }

        final detalle = partes.join(' y ');

        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Row(
              children: [
                Icon(Icons.notifications_active, color: Color(0xFF20A39E)),
                SizedBox(width: 9),
                Expanded(child: Text('Tenés novedades')),
              ],
            ),
            content: Text(
              'Al ingresar a BUSCAPET encontramos $detalle.\n\n'
              'Podés revisarlos desde tu Perfil, en Mis avisos y Mis conversaciones.',
            ),
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF20A39E),
                ),
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Continuar'),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      debugPrint('No se pudo consultar el resumen de notificaciones: $error');
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const InicioPage()),
    );
  }

  Future<void> _iniciarSesion() async {
    final email = _emailController.text.trim();
    final contrasena = _contrasenaController.text.trim();

    if (email.isEmpty || contrasena.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el correo y la contraseña.')),
      );
      return;
    }

    final inicioCorrecto = await _viewModel.iniciarSesion(email, contrasena);

    if (!mounted) return;

    if (inicioCorrecto) {
      await _continuarAlInicio();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.mensajeError ?? 'No se pudo iniciar sesión.',
          ),
        ),
      );
    }
  }

  Future<void> _iniciarSesionConGoogle() async {
    final inicioCorrecto = await _viewModel.iniciarSesionConGoogle(
      aceptarTerminos: _aceptoDocumentosGoogle,
    );

    if (!mounted) return;

    if (inicioCorrecto) {
      await _continuarAlInicio();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.mensajeError ?? 'No se pudo iniciar sesión con Google.',
          ),
        ),
      );
    }
  }

  void _abrirRegistro() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegistroPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F9F6),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 250,
                      height: 155,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF222222),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _campoTexto(
                      controller: _emailController,
                      etiqueta: 'Correo electrónico',
                      icono: Icons.email_outlined,
                      tipoTeclado: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _campoTexto(
                      controller: _contrasenaController,
                      etiqueta: 'Contraseña',
                      icono: Icons.lock_outline,
                      ocultarTexto: true,
                    ),
                    const SizedBox(height: 18),
                    _botonPrincipal(),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      value: _aceptoDocumentosGoogle,
                      onChanged: (valor) => setState(() => _aceptoDocumentosGoogle = valor ?? false),
                      activeColor: const Color(0xFF20A39E),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: Wrap(
                        children: [
                          const Text('Acepto los ', style: TextStyle(fontSize: 12)),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TerminosCondicionesPage())),
                            child: const Text('Términos y Condiciones', style: TextStyle(fontSize: 12, color: Color(0xFF20A39E), decoration: TextDecoration.underline)),
                          ),
                          const Text(' y la ', style: TextStyle(fontSize: 12)),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PoliticaPrivacidadPage())),
                            child: const Text('Política de Privacidad', style: TextStyle(fontSize: 12, color: Color(0xFF20A39E), decoration: TextDecoration.underline)),
                          ),
                        ],
                      ),
                    ),
                    _botonGoogle(),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '¿No tienes una cuenta?',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF555555),
                          ),
                        ),
                        TextButton(
                          onPressed: _abrirRegistro,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.only(left: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'REGÍSTRATE',
                            style: TextStyle(
                              color: Color(0xFF20A39E),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required String etiqueta,
    required IconData icono,
    TextInputType? tipoTeclado,
    bool ocultarTexto = false,
  }) {
    return SizedBox(
      height: 60,
      child: TextField(
        controller: controller,
        keyboardType: tipoTeclado,
        obscureText: ocultarTexto,
        style: const TextStyle(fontSize: 15, color: Color(0xFF444444)),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          labelText: etiqueta,
          labelStyle: const TextStyle(fontSize: 15, color: Color(0xFF666666)),
          prefixIcon: Icon(icono, color: const Color(0xFF20A39E), size: 22),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9DEDC), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF20A39E), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _botonPrincipal() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF20A39E).withValues(alpha: 0.20),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _viewModel.cargando ? null : _iniciarSesion,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF20A39E),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(
            0xFF20A39E,
          ).withValues(alpha: 0.55),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _viewModel.cargando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Text(
                'INICIAR SESIÓN',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _botonGoogle() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _viewModel.cargando ? null : _iniciarSesionConGoogle,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF333333),
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFD9DEDC), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google_logo.png', width: 22, height: 22),
            const SizedBox(width: 10),
            const Text(
              'Continuar con Google',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
