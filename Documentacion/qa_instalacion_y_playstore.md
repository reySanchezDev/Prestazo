# QA local y compatibilidad con Google Play

## Diagnóstico del conflicto de instalación

El APK QA local tiene:

- Package ID: `com.prestamos.prestamos_app`
- Version code: `1`
- Version name: `1.0.0`
- Certificado: Upload Key de Prestazo
- SHA-256: `F7:A0:AF:0D:E6:A5:B7:61:00:DC:B0:48:87:C1:DB:09:F5:94:90:DE:28:32:73:69:FC:BD:6B`

La versión instalada desde Google Play utiliza el mismo Package ID, pero el APK descargado por el dispositivo está firmado por la **App Signing Key de Google Play**. Google Play usa la Upload Key únicamente para aceptar el AAB; después firma los artefactos distribuidos con su App Signing Key.

Por eso Android muestra “conflicto con un paquete” cuando se intenta instalar el APK QA local encima de la aplicación instalada desde Play. No significa que la Upload Key esté mal ni que el AAB vaya a fallar en Google Play.

## Matriz correcta de pruebas

### Probar APK local

- Instalarlo en un dispositivo sin la versión de Play instalada; o
- desinstalar primero la versión de Play, aceptando que Android puede eliminar sus datos locales.

El APK local no debe usarse para probar una actualización encima de la versión de Play.

### Probar actualización real

- Generar un AAB release con la Upload Key autorizada.
- Incrementar `versionCode` respecto a la versión publicada.
- Subirlo a una pista de prueba interna/cerrada de Google Play.
- Instalar la versión de prueba desde Google Play en el dispositivo.

Ese flujo prueba simultáneamente la firma que recibirá el usuario, la actualización sobre la instalación existente y las reglas de versionado de Play.

## Requisito para la próxima publicación

El APK actual conserva `versionCode 1` porque fue generado para QA. Para una actualización de Play no se debe reutilizar ese valor: hay que usar un `versionCode` mayor que el publicado y verificar el AAB antes de subirlo. La firma del AAB debe coincidir con la Upload Key autorizada; la firma final distribuida será gestionada por Google Play.

No se debe cambiar el Package ID ni generar otro keystore.
