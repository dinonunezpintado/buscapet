import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'avisos_page.dart';
import 'conversaciones_page.dart';
import '../services/notificaciones_service.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  static const Color _verde = Color(0xFF20A39E);
  static const Color _naranja = Color(0xFFFF7A59);
  static const Color _fondo = Color(0xFFF7F9F6);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get _usuario => _auth.currentUser;

  bool _eliminandoCuenta = false;

  Future<String?> _pedirContrasena() async {
    final controlador = TextEditingController();
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar identidad'),
        content: TextField(
          controller: controlador,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Contraseña actual',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controlador.text),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    controlador.dispose();
    return resultado;
  }

  Future<void> _eliminarDocumentos(Query query) async {
    final documentos = await query.get();
    for (var inicio = 0; inicio < documentos.docs.length; inicio += 400) {
      final lote = _firestore.batch();
      final fin = (inicio + 400 < documentos.docs.length)
          ? inicio + 400
          : documentos.docs.length;
      for (final documento in documentos.docs.sublist(inicio, fin)) {
        lote.delete(documento.reference);
      }
      await lote.commit();
    }
  }


  Future<void> _salirDeLaApp() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Salir de BUSCAPET'),
        content: const Text('¿Querés cerrar la aplicación?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _naranja),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      await SystemNavigator.pop();
    }
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Querés salir de tu cuenta de BUSCAPET?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await GoogleSignIn.instance.signOut();
      await _auth.signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cerrar la sesión: $e')),
      );
    }
  }

  Future<void> _eliminarCuenta() async {
    if (_eliminandoCuenta) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar mi cuenta'),
        content: const Text(
          'Se eliminarán tu cuenta, tus publicaciones, avisos y conversaciones. '
          'Esta acción es definitiva y no se puede deshacer. ¿Querés continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _naranja),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar cuenta'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    final usuario = _usuario;
    if (usuario == null) return;

    setState(() => _eliminandoCuenta = true);
    try {
      final proveedores = usuario.providerData.map((p) => p.providerId).toSet();
      if (proveedores.contains('password')) {
        final contrasena = await _pedirContrasena();
        if (contrasena == null || contrasena.isEmpty) return;
        final email = usuario.email;
        if (email == null) throw Exception('La cuenta no tiene correo asociado.');
        final credencial = EmailAuthProvider.credential(
          email: email,
          password: contrasena,
        );
        await usuario.reauthenticateWithCredential(credencial);
      } else if (proveedores.contains('google.com')) {
        final google = GoogleSignIn.instance;
        await google.initialize();
        final cuenta = await google.authenticate();
        final token = cuenta.authentication.idToken;
        if (token == null) {
          throw Exception('No se pudo confirmar la identidad con Google.');
        }
        final credencial = GoogleAuthProvider.credential(idToken: token);
        await usuario.reauthenticateWithCredential(credencial);
      } else {
        throw Exception(
          'Este método de acceso requiere una nueva autenticación. '
          'Cerrá sesión e ingresá nuevamente.',
        );
      }

      // Eliminar publicaciones propias.
      await _eliminarDocumentos(
        _firestore.collection('publicaciones')
            .where('usuarioId', isEqualTo: usuario.uid),
      );

      // Eliminar avisos recibidos y enviados.
      await _eliminarDocumentos(
        _firestore.collection('avisos')
            .where('idDueno', isEqualTo: usuario.uid),
      );
      await _eliminarDocumentos(
        _firestore.collection('avisos')
            .where('idRemitente', isEqualTo: usuario.uid),
      );

      // Eliminar conversaciones y sus mensajes.
      final conversaciones = await _firestore.collection('conversaciones')
          .where('idDueno', isEqualTo: usuario.uid).get();
      final conversacionesComoRemitente =
          await _firestore.collection('conversaciones')
              .where('idRemitente', isEqualTo: usuario.uid).get();
      final ids = <String>{
        ...conversaciones.docs.map((d) => d.id),
        ...conversacionesComoRemitente.docs.map((d) => d.id),
      };
      for (final id in ids) {
        await _eliminarDocumentos(
          _firestore.collection('conversaciones')
              .doc(id).collection('mensajes'),
        );
        await _firestore.collection('conversaciones').doc(id).delete();
      }

      await _firestore.collection('usuarios').doc(usuario.uid).delete();
      await usuario.delete();
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tu cuenta fue eliminada correctamente.')),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final mensaje = e.code == 'requires-recent-login'
          ? 'Por seguridad, cerrá sesión e ingresá nuevamente antes de eliminar la cuenta.'
          : 'No se pudo eliminar la cuenta: ${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar la cuenta: $e')),
      );
    } finally {
      if (mounted) setState(() => _eliminandoCuenta = false);
    }
  }

  Future<void> _eliminarPublicacion(String id, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: Text(
          '¿Querés eliminar la publicación de $nombre? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _naranja),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      final usuario = _usuario;
      if (usuario == null) throw Exception('Debés iniciar sesión nuevamente.');

      final referencia = _firestore.collection('publicaciones').doc(id);
      final documento = await referencia.get();

      if (!documento.exists || documento.data()?['usuarioId'] != usuario.uid) {
        throw Exception('Solo podés eliminar tus propias publicaciones.');
      }

      await referencia.delete();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Publicación eliminada.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo eliminar: $e')));
    }
  }

  Future<void> _marcarEncontrada(String id, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Mascota reencontrada?'),
        content: Text(
          'Confirmá que $nombre volvió con su dueño. La publicación quedará marcada como encontrada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Todavía no'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _verde),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, confirmar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      final usuario = _usuario;
      if (usuario == null) throw Exception('Debés iniciar sesión nuevamente.');

      final referencia = _firestore.collection('publicaciones').doc(id);
      final documento = await referencia.get();
      final datos = documento.data();

      if (!documento.exists || datos?['usuarioId'] != usuario.uid) {
        throw Exception(
          'Solo el dueño de la publicación puede confirmar el reencuentro.',
        );
      }

      await referencia.update({
        'estado': 'encontrada',
        'fechaReencuentro': FieldValue.serverTimestamp(),
        'reencuentroConfirmado': true,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '¡Reencuentro confirmado! Gracias por actualizar BUSCAPET.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo actualizar: $e')));
    }
  }

  String _nombreDesdeDatos(Map<String, dynamic>? datos) {
    final nombre = (datos?['nombre'] ?? '').toString().trim();
    final apellido = (datos?['apellido'] ?? '').toString().trim();
    final completo = '$nombre $apellido'.trim();
    if (completo.isNotEmpty) return completo;
    if ((_usuario?.displayName ?? '').trim().isNotEmpty) {
      return _usuario!.displayName!;
    }
    return 'Usuario BUSCAPET';
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _usuario;

    if (usuario == null) {
      return Scaffold(
        backgroundColor: _fondo,
        appBar: AppBar(
          title: const Text('Mi perfil'),
          backgroundColor: _verde,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Iniciá sesión para ver tu perfil.')),
      );
    }

    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        title: const Text('Mi perfil'),
        backgroundColor: _verde,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _firestore.collection('usuarios').doc(usuario.uid).snapshots(),
        builder: (context, usuarioSnapshot) {
          final datosUsuario = usuarioSnapshot.data?.data();
          final nombre = _nombreDesdeDatos(datosUsuario);
          final email =
              (datosUsuario?['email'] ?? usuario.email ?? 'Sin correo')
                  .toString();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: _verde.withValues(alpha: 0.13),
                      backgroundImage: usuario.photoURL != null
                          ? NetworkImage(usuario.photoURL!)
                          : null,
                      child: usuario.photoURL == null
                          ? const Icon(Icons.person, size: 44, color: _verde)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _verde.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Mi cuenta BUSCAPET',
                        style: TextStyle(
                          color: _verde,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Acceso a los avisos que otros usuarios enviaron al dueño.
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestore
                    .collection('avisos')
                    .where('idDueno', isEqualTo: usuario.uid)
                    .snapshots(),
                builder: (context, avisosSnapshot) {
                  final avisos = avisosSnapshot.data?.docs ?? [];
                  final cantidadNuevos = avisos
                      .where((aviso) => aviso.data()['estado'] == 'nuevo')
                      .length;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _verde.withValues(alpha: 0.25)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _verde.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.mark_chat_unread_outlined,
                          color: _verde,
                          size: 27,
                        ),
                      ),
                      title: const Text(
                        'Mis avisos',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        avisosSnapshot.hasError
                            ? 'No se pudieron cargar los avisos'
                            : !avisosSnapshot.hasData
                            ? 'Cargando avisos...'
                            : avisos.isEmpty
                            ? 'Todavía no recibiste avisos'
                            : '${avisos.length} aviso(s) recibido(s)',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cantidadNuevos > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _naranja,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$cantidadNuevos',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right, color: _verde),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AvisosPage()),
                        );
                      },
                    ),
                  );
                },
              ),

              // Acceso al historial de chats privados y contador en tiempo real.
              StreamBuilder<ResumenNotificaciones>(
                stream: NotificacionesService().escucharResumen(),
                builder: (context, resumenSnapshot) {
                  final mensajesPendientes =
                      resumenSnapshot.data?.mensajesNoLeidos ?? 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _verde.withValues(alpha: 0.25)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _verde.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.forum_outlined,
                          color: _verde,
                          size: 27,
                        ),
                      ),
                      title: const Text(
                        'Mis conversaciones',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: const Text(
                        'Chats privados sobre tus publicaciones',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (mensajesPendientes > 0)
                            Container(
                              constraints: const BoxConstraints(
                                minWidth: 22,
                                minHeight: 22,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _naranja,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                mensajesPendientes > 99
                                    ? '99+'
                                    : '$mensajesPendientes',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right, color: _verde),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ConversacionesPage(),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 22),
              const Row(
                children: [
                  Icon(Icons.pets, color: _verde, size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mis publicaciones',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF444444),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestore
                    .collection('publicaciones')
                    .where('usuarioId', isEqualTo: usuario.uid)
                    .snapshots(),
                builder: (context, publicacionesSnapshot) {
                  if (publicacionesSnapshot.hasError) {
                    return _mensajeEstado(
                      'No se pudieron cargar tus publicaciones. Revisá la conexión e intentá nuevamente.',
                      Icons.cloud_off,
                    );
                  }
                  if (!publicacionesSnapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(
                        child: CircularProgressIndicator(color: _verde),
                      ),
                    );
                  }

                  final documentos = publicacionesSnapshot.data!.docs.toList();
                  documentos.sort((a, b) {
                    final fechaA = a.data()['fechaCreacion'];
                    final fechaB = b.data()['fechaCreacion'];
                    final millisA = fechaA is Timestamp
                        ? fechaA.millisecondsSinceEpoch
                        : 0;
                    final millisB = fechaB is Timestamp
                        ? fechaB.millisecondsSinceEpoch
                        : 0;
                    return millisB.compareTo(millisA);
                  });

                  if (documentos.isEmpty) {
                    return _mensajeEstado(
                      'Todavía no publicaste ninguna mascota.',
                      Icons.photo_camera_outlined,
                    );
                  }

                  return Column(
                    children: documentos.map((documento) {
                      final datos = documento.data();
                      final nombreMascota =
                          (datos['nombreMascota'] ?? 'Mascota sin nombre')
                              .toString();
                      final tipo = (datos['tipo'] ?? 'Publicación').toString();
                      final estado = (datos['estado'] ?? 'activa')
                          .toString()
                          .toLowerCase();
                      final imagen = (datos['urlImagen'] ?? '').toString();
                      final encontrada =
                          estado == 'encontrada' || estado == 'encontrado';
                      final tipoNormalizado = tipo.toLowerCase().replaceAll(
                        'í',
                        'i',
                      );
                      final esPerdida =
                          tipoNormalizado.contains('perdi') ||
                          tipoNormalizado.contains('perd');

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE7ECE8)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 88,
                                      height: 88,
                                      child: imagen.isNotEmpty
                                          ? Image.network(
                                              imagen,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  _imagenVacia(),
                                            )
                                          : _imagenVacia(),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nombreMascota,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          tipo,
                                          style: TextStyle(
                                            color:
                                                tipoNormalizado.contains(
                                                  'encontre',
                                                )
                                                ? _naranja
                                                : _verde,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          (datos['ubicacion'] ??
                                                  'Ubicación no indicada')
                                              .toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.black54,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: encontrada
                                                ? const Color(0xFFE3F5E9)
                                                : const Color(0xFFEAF5F4),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            encontrada
                                                ? 'Encontrada'
                                                : 'Activa',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: encontrada
                                                  ? Colors.green.shade800
                                                  : _verde,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (esPerdida && !encontrada)
                                    OutlinedButton.icon(
                                      onPressed: () => _marcarEncontrada(
                                        documento.id,
                                        nombreMascota,
                                      ),
                                      icon: const Icon(
                                        Icons.check_circle_outline,
                                        size: 18,
                                      ),
                                      label: const Text('Marcar encontrada'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _verde,
                                        side: const BorderSide(color: _verde),
                                      ),
                                    ),
                                  OutlinedButton.icon(
                                    onPressed: () => _eliminarPublicacion(
                                      documento.id,
                                      nombreMascota,
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                    ),
                                    label: const Text('Eliminar'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _naranja,
                                      side: const BorderSide(color: _naranja),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Cuenta y aplicación',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF444444),
                  ),
                ),
              ),
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.logout, color: _verde),
                  title: const Text(
                    'Cerrar sesión',
                    style: TextStyle(
                      color: _verde,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('Salir de tu cuenta BUSCAPET'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _cerrarSesion,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.delete_forever, color: _naranja),
                  title: const Text(
                    'Eliminar mi cuenta',
                    style: TextStyle(
                      color: _naranja,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Eliminar definitivamente tu cuenta y tus datos',
                  ),
                  trailing: _eliminandoCuenta
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _eliminandoCuenta ? null : _eliminarCuenta,
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  onPressed: _salirDeLaApp,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black45,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.exit_to_app, size: 17),
                  label: const Text(
                    'Salir de la aplicación',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  Widget _mensajeEstado(String texto, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icono, color: _verde, size: 38),
          const SizedBox(height: 10),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _imagenVacia() {
    return Container(
      color: const Color(0xFFEAF5F4),
      child: const Icon(Icons.pets, color: _verde, size: 34),
    );
  }
}
