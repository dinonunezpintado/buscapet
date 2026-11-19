# BUSCAPET

```{=html}
<p align="center">
```
`<img src="assets/images/logo.png" alt="Logo de BUSCAPET" width="220">`{=html}
```{=html}
</p>
```
```{=html}
<p align="center">
```
**Aplicación móvil para ayudar en la búsqueda y el reencuentro de
mascotas.**
```{=html}
</p>
```

------------------------------------------------------------------------

## Acerca del proyecto

**BUSCAPET** es una aplicación móvil desarrollada para conectar a
personas que han perdido o encontrado mascotas. Su objetivo es facilitar
la difusión de publicaciones, ayudar a identificar la ubicación de los
animales y permitir la comunicación entre las personas involucradas.

El proyecto está desarrollado con **Flutter** y utiliza servicios de
**Firebase** para la autenticación y el almacenamiento de información.

## Funcionalidades principales

-   **Registro e inicio de sesión:** creación de cuentas y autenticación
    de usuarios.
-   **Publicaciones de mascotas perdidas o encontradas:** permite
    compartir información para ayudar a localizar o identificar
    animales.
-   **Pantalla de inicio:** visualización de las publicaciones
    disponibles.
-   **Mapa y ubicación:** permite consultar la ubicación relacionada con
    una publicación.
-   **Chat entre usuarios:** comunicación mediante conversaciones y
    mensajes en las publicaciones Premium.
-   **Notificaciones dentro de la aplicación:** avisos sobre nuevas
    interacciones y mensajes.
-   **Funciones Premium:** opción de acceder a recursos Premium
    asociados a las publicaciones.
-   **Términos y condiciones y política de privacidad:** información
    legal y registro de aceptación durante el proceso de registro.


## Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Flutter | Desarrollo de la aplicación móvil |
| Dart | Lenguaje de programación |
| Firebase Authentication | Autenticación de usuarios |
| Cloud Firestore | Base de datos NoSQL |


## Capturas de pantalla

Las imágenes de esta sección se encuentran en la carpeta `screenshots/`,
ubicada en la raíz del proyecto.

### Pantalla de inicio

![Pantalla de inicio de BUSCAPET](screenshots/pantalla-inicio.jpg)

### Inicio de sesión

![Pantalla de inicio de sesión](screenshots/inicio-sesion.jpg)

### Registro de usuario

![Pantalla de registro](screenshots/registro.jpg)

### Publicación de una mascota

![Pantalla de publicación](screenshots/publicacion-mascota.jpg)

### Mapa y ubicación

![Pantalla del mapa](screenshots/mapa.jpg)

### Integración con smartwatch

Visualización de la distancia y el tiempo estimado para llegar hasta la
mascota seleccionada en el mapa, mediante un smartwatch.

![BUSCAPET en smartwatch](screenshots/wearable.png)

### Conversaciones y mensajes

![Pantalla de conversaciones](screenshots/conversaciones.jpg)

### Funciones Premium

![Pantalla Premium](screenshots/premium.jpg)

## Requisitos para ejecutar el proyecto

-   Flutter SDK instalado.
-   Visual Studio Code o Android Studio.
-   Un dispositivo Android o un emulador.
-   Configuración del proyecto Firebase utilizado por la aplicación.

## Instalación y ejecución

1.  Clonar el repositorio:

    ``` bash
    git clone https://github.com/dinonunezpintado/buscapet.git
    ```

2.  Ingresar a la carpeta del proyecto:

    ``` bash
    cd buscapet
    ```

3.  Instalar las dependencias:

    ``` bash
    flutter pub get
    ```

4.  Ejecutar la aplicación:

    ``` bash
    flutter run
    ```

> **Nota:** para ejecutar el proyecto correctamente, se deben configurar
> los archivos y credenciales de Firebase correspondientes al entorno
> utilizado. No se deben publicar contraseñas, claves privadas ni
> credenciales sensibles en el repositorio.

## Generar APK para Android

Para generar el archivo APK de instalación, ejecutar:

``` bash
flutter build apk --release
```

El archivo se generará en la siguiente ubicación:

``` text
build/app/outputs/flutter-apk/app-release.apk
```

## Estructura del proyecto

La estructura principal de la aplicación está organizada de la siguiente
manera:

``` text
lib/
├── services/    # Servicios e integración con Firebase
├── view/        # Pantallas e interfaz de usuario
└── viewmodel/   # Lógica de presentación y gestión del estado

assets/
└── images/      # Imágenes y recursos visuales

screenshots/     # Capturas de pantalla para el README
```

## Estado del proyecto

BUSCAPET es un proyecto académico en desarrollo creado por Daniel Howell y Dino Núñez, alumnos del TADS IFSul - Campus Santana do Livramento. Sus funcionalidades y su interfaz pueden recibir mejoras durante las siguientes etapas.

------------------------------------------------------------------------

```{=html}
<p align="center">
```
**BUSCAPET --- Juntos los encontramos.**
```{=html}
</p>
```
