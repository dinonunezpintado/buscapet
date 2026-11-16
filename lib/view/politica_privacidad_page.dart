import 'package:flutter/material.dart';

class PoliticaPrivacidadPage extends StatelessWidget {
  const PoliticaPrivacidadPage({super.key});

  static const _secciones = <(String, String)>[
    ('1. Información recopilada', 'BUSCAPET puede tratar datos proporcionados por el usuario, como nombre, apellido y correo electrónico; datos de autenticación; fotografías e información de las mascotas; publicaciones; conversaciones y datos técnicos necesarios para el funcionamiento de la aplicación.'),
    ('2. Uso de la información', 'La información se utiliza para crear y administrar cuentas, publicar avisos, facilitar el contacto entre usuarios, mostrar funciones de la aplicación y mantener la seguridad y el funcionamiento del servicio.'),
    ('3. Ubicación', 'Si el usuario utiliza funciones basadas en mapas o ubicación, ciertos datos de ubicación pueden utilizarse para mostrar o contextualizar publicaciones. El usuario debe revisar la información que comparte en cada publicación.'),
    ('4. Servicios externos', 'BUSCAPET utiliza servicios de Firebase para funciones como autenticación, almacenamiento de datos y notificaciones. El tratamiento de datos por esos servicios también se rige por las políticas de sus respectivos proveedores.'),
    ('5. Compartir información', 'La información incluida en publicaciones puede ser visible para otros usuarios de la aplicación. BUSCAPET no debe utilizarse para publicar datos personales de terceros sin autorización.'),
    ('6. Seguridad', 'Se aplican mecanismos técnicos disponibles para proteger la información. Sin embargo, ningún sistema puede garantizar seguridad absoluta.'),
    ('7. Derechos del usuario', 'El usuario puede solicitar información, corrección o eliminación de sus datos mediante el medio de contacto informado por el responsable de BUSCAPET, sin perjuicio de las obligaciones legales aplicables.'),
    ('8. Cambios y contacto', 'Esta política puede actualizarse. La versión vigente estará disponible en la aplicación. El responsable deberá mantener publicado un medio de contacto válido para consultas relacionadas con privacidad.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F9F6),
        appBar: AppBar(title: const Text('Política de Privacidad'), backgroundColor: const Color(0xFF20A39E), foregroundColor: Colors.white),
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
