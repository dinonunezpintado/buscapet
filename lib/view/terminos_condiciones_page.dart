import 'package:flutter/material.dart';

class TerminosCondicionesPage extends StatelessWidget {
  const TerminosCondicionesPage({super.key});

  static const _secciones = <(String, String)>[
    ('1. Aceptación', 'Al registrarse y utilizar BUSCAPET, el usuario declara que leyó y acepta estos Términos y Condiciones y la Política de Privacidad.'),
    ('2. Finalidad', 'BUSCAPET es una aplicación destinada a facilitar la publicación y consulta de avisos sobre mascotas perdidas y encontradas, y el contacto entre sus usuarios.'),
    ('3. Responsabilidad del usuario', 'Cada usuario es responsable de la veracidad, exactitud y actualización de la información que publica, así como del uso respetuoso de la aplicación.'),
    ('4. Publicaciones', 'Las publicaciones deben estar relacionadas con mascotas perdidas o encontradas. No se debe publicar contenido falso, engañoso, ofensivo o que vulnere derechos de terceros.'),
    ('5. Estado de las publicaciones y mascotas encontradas', 'Cuando una mascota es encontrada, el usuario responsable debe marcar la publicación como «Encontrada». Al hacerlo, la publicación deja de mostrarse entre las publicaciones activas generales. La publicación no se elimina: permanece disponible en el perfil del usuario como parte de su historial.'),
    ('6. Comunicación', 'BUSCAPET facilita herramientas de comunicación entre usuarios. Los usuarios deben mantener un trato respetuoso y tomar las precauciones necesarias al coordinar encuentros o intercambiar información.'),
    ('7. Funciones gratuitas y Premium', 'La aplicación puede ofrecer funciones gratuitas y opciones Premium o publicaciones destacadas. Las condiciones y características de estas opciones se informarán dentro de la aplicación.'),
    ('8. Disponibilidad', 'Se procura mantener el servicio disponible, pero no se garantiza que funcione sin interrupciones, errores o períodos de mantenimiento.'),
    ('9. Modificaciones y contacto', 'Estos términos pueden actualizarse cuando sea necesario. La versión vigente estará disponible en la aplicación. Para consultas, el usuario podrá utilizar el medio de contacto informado por el responsable de BUSCAPET.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F9F6),
        appBar: AppBar(title: const Text('Términos y Condiciones'), backgroundColor: const Color(0xFF20A39E), foregroundColor: Colors.white),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Image.asset(
                'assets/images/logo.png',
                width: 230,
                height: 150,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 18),
            for (final seccion in _secciones) ...[
              Text(seccion.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
              const SizedBox(height: 6),
              Text(seccion.$2, style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF555555))),
              const SizedBox(height: 16),
            ],
          ],
        ),
      );
}
