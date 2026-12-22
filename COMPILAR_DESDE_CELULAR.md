# Obtener el APK de GOD FINDER usando solo el celular

Este proyecto incluye un flujo de compilación en la nube con GitHub Actions.
No instala Android Studio ni Flutter en tu teléfono. GitHub compila el APK en sus servidores.

## Necesitas
- Una cuenta de GitHub.
- El ZIP de este proyecto.
- Navegador del celular.

## Pasos
1. Entra a https://github.com y crea una cuenta o inicia sesión.
2. Crea un repositorio nuevo llamado `god-finder`.
   - Déjalo como **Private** si quieres mantener el código privado.
   - No marques la opción de añadir README, .gitignore ni licencia.
3. Descomprime este ZIP en tu celular usando el gestor de archivos.
4. En el repositorio, usa **Add file → Upload files** y sube el contenido de la carpeta del proyecto, incluyendo la carpeta oculta `.github`.
   - Si tu navegador/gestor no permite subir carpetas, usa la vista de escritorio del navegador o un gestor de archivos que permita seleccionar varios archivos y carpetas.
   - Asegúrate de que `.github/workflows/android-apk.yml` quede en esa ruta exacta.
5. Pulsa **Commit changes**.
6. En el repositorio abre la pestaña **Actions**. Selecciona **Build GOD FINDER APK**.
7. Espera a que el trabajo termine con una marca verde. Abre la ejecución y baja a **Artifacts**.
8. Descarga `GOD-FINDER-APK`, descomprime el archivo descargado y tendrás `app-debug.apk`.
9. Abre el APK en tu Android. Si Android lo solicita, permite la instalación para ese archivo/navegador. Instala solo el APK que tú generaste desde tu propio repositorio.

## Si falla
Abre la ejecución en Actions, entra al paso que aparece en rojo y copia el mensaje de error. No compartas tokens, contraseñas ni claves privadas.

## Límites actuales de esta versión
- Es una compilación **debug** para pruebas, no una versión firmada para publicar.
- La búsqueda de estructuras depende de un servicio externo.
- El mapa todavía no muestra biomas reales.
- El catálogo de minerales es informativo; no localiza minerales por semilla.
- GOD LINK todavía no controla interruptores del pack ni se conecta a GOD UI.
- No se puede prometer compatibilidad con versiones futuras de Bedrock antes de probarlas y actualizar perfiles/servicios.

El proyecto no contiene contraseñas ni credenciales de firma.
