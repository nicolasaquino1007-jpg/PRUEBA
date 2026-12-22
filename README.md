# GOD FINDER Android v0.4 — compilación en la nube

Incluye el código Flutter de GOD FINDER v0.3 y un flujo GitHub Actions para compilar un APK debug en la nube sin instalar Flutter en el celular.

## Funciones incluidas
- Interfaz Android Material 3 con identidad GF morada/negra.
- Búsqueda de estructuras Bedrock mediante el servicio externo MineSeedFinder.
- Selección de tipos de estructura, perfil de versión y radio.
- Resultados con coordenadas X/Z y distancia.
- Perfil activo guardado localmente.
- Catálogo informativo de minerales.
- Pantalla de mapa de preparación y pantalla informativa GOD LINK.

## Crear el APK desde el celular
Sigue `COMPILAR_DESDE_CELULAR.md`. El workflow `.github/workflows/android-apk.yml` compila `app-debug.apk` en GitHub Actions y lo publica como artefacto descargable durante 14 días.

## Limitaciones honestas
- El APK aún no se ha compilado ni probado en un dispositivo real.
- La búsqueda de estructuras depende de una API externa y de los tipos/versiones que esta soporte.
- El mapa no muestra biomas reales todavía.
- Los minerales no se detectan por semilla.
- GOD LINK no está conectado a GOD UI y no controla interruptores.
- La compatibilidad futura no puede garantizarse sin actualizar y probar la aplicación.

La API externa recibe la semilla, versión, radio y tipos seleccionados. No introduzcas datos privados.
