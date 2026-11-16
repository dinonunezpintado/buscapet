import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResumenNotificaciones {
  final int avisosNuevos;
  final int mensajesNoLeidos;
  final int conversacionesConMensajesNuevos;

  const ResumenNotificaciones({
    required this.avisosNuevos,
    required this.mensajesNoLeidos,
    required this.conversacionesConMensajesNuevos,
  });

  int get total => avisosNuevos + mensajesNoLeidos;

  bool get tieneNovedades => total > 0;
}

class NotificacionesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<ResumenNotificaciones> obtenerResumen() async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return const ResumenNotificaciones(
        avisosNuevos: 0,
        mensajesNoLeidos: 0,
        conversacionesConMensajesNuevos: 0,
      );
    }

    final avisosSnapshot = await _firestore
        .collection('avisos')
        .where('idDueno', isEqualTo: usuario.uid)
        .get();

    final avisosNuevos = avisosSnapshot.docs
        .where((doc) => doc.data()['estado'] == 'nuevo')
        .length;

    final conversacionesSnapshot = await _firestore
        .collection('conversaciones')
        .where('participantes', arrayContains: usuario.uid)
        .get();

    var mensajesNoLeidos = 0;
    var conversacionesConMensajesNuevos = 0;

    for (final conversacion in conversacionesSnapshot.docs) {
      final mensajesSnapshot = await conversacion.reference
          .collection('mensajes')
          .get();

      var pendientes = 0;
      for (final mensaje in mensajesSnapshot.docs) {
        final datos = mensaje.data();
        if (datos['remitenteId'] != usuario.uid && datos['leido'] != true) {
          pendientes++;
        }
      }

      mensajesNoLeidos += pendientes;
      if (pendientes > 0) {
        conversacionesConMensajesNuevos++;
      }
    }

    return ResumenNotificaciones(
      avisosNuevos: avisosNuevos,
      mensajesNoLeidos: mensajesNoLeidos,
      conversacionesConMensajesNuevos: conversacionesConMensajesNuevos,
    );
  }

  /// Escucha avisos y mensajes recibidos sin leer mientras la app está abierta.
  /// Solo consulta las conversaciones en las que participa el usuario.
  Stream<ResumenNotificaciones> escucharResumen() {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return Stream.value(
        const ResumenNotificaciones(
          avisosNuevos: 0,
          mensajesNoLeidos: 0,
          conversacionesConMensajesNuevos: 0,
        ),
      );
    }

    late StreamController<ResumenNotificaciones> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? avisosSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? conversacionesSub;
    final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
    mensajesSubs = {};
    final Map<String, int> pendientesPorConversacion = {};
    var cantidadAvisos = 0;
    var primerErrorEnviado = false;

    void emitir() {
      if (!controller.isClosed) {
        final totalMensajes = pendientesPorConversacion.values.fold<int>(
          0,
          (total, cantidad) => total + cantidad,
        );
        final conversacionesConPendientes = pendientesPorConversacion.values
            .where((cantidad) => cantidad > 0)
            .length;

        controller.add(
          ResumenNotificaciones(
            avisosNuevos: cantidadAvisos,
            mensajesNoLeidos: totalMensajes,
            conversacionesConMensajesNuevos: conversacionesConPendientes,
          ),
        );
      }
    }

    controller = StreamController<ResumenNotificaciones>(
      onListen: () {
        avisosSub = _firestore
            .collection('avisos')
            .where('idDueno', isEqualTo: usuario.uid)
            .snapshots()
            .listen(
              (snapshot) {
                cantidadAvisos = snapshot.docs
                    .where((doc) => doc.data()['estado'] == 'nuevo')
                    .length;
                emitir();
              },
              onError: (Object error) {
                if (!primerErrorEnviado && !controller.isClosed) {
                  primerErrorEnviado = true;
                  controller.addError(error);
                }
              },
            );

        conversacionesSub = _firestore
            .collection('conversaciones')
            .where('participantes', arrayContains: usuario.uid)
            .snapshots()
            .listen(
              (snapshot) async {
                final idsActuales = snapshot.docs.map((doc) => doc.id).toSet();
                final idsAnteriores = mensajesSubs.keys.toSet();

                for (final id in idsAnteriores.difference(idsActuales)) {
                  await mensajesSubs.remove(id)?.cancel();
                  pendientesPorConversacion.remove(id);
                }

                for (final conversacion in snapshot.docs) {
                  final id = conversacion.id;
                  if (mensajesSubs.containsKey(id)) continue;

                  pendientesPorConversacion[id] = 0;
                  final suscripcion = conversacion.reference
                      .collection('mensajes')
                      .snapshots()
                      .listen(
                        (mensajesSnapshot) {
                          var pendientes = 0;
                          for (final mensaje in mensajesSnapshot.docs) {
                            final datos = mensaje.data();
                            if (datos['remitenteId'] != usuario.uid &&
                                datos['leido'] != true) {
                              pendientes++;
                            }
                          }
                          pendientesPorConversacion[id] = pendientes;
                          emitir();
                        },
                        onError: (Object error) {
                          if (!primerErrorEnviado && !controller.isClosed) {
                            primerErrorEnviado = true;
                            controller.addError(error);
                          }
                        },
                      );
                  mensajesSubs[id] = suscripcion;
                }

                emitir();
              },
              onError: (Object error) {
                if (!primerErrorEnviado && !controller.isClosed) {
                  primerErrorEnviado = true;
                  controller.addError(error);
                }
              },
            );
      },
      onCancel: () async {
        await avisosSub?.cancel();
        await conversacionesSub?.cancel();
        for (final suscripcion in mensajesSubs.values) {
          await suscripcion.cancel();
        }
        mensajesSubs.clear();
        pendientesPorConversacion.clear();
      },
    );

    return controller.stream;
  }
}
