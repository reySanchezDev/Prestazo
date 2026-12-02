# Firma release de Prestazo

## Configuracion inicial local

1. Confirmar que existe `C:\Keys\Prestazo\prestazo-upload-keystore.jks`.
2. Ejecutar desde la raiz del proyecto:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\configure_release_signing.ps1
   ```

3. Introducir una sola contraseña para el keystore y el alias `prestazo`, y confirmarla cuando el script la solicite. La entrada es oculta.
   En Windows PowerShell 5.1, escribe la contraseña o usa el menú contextual de la consola para pegarla; no uses `Ctrl+V` dentro del prompt oculto, porque puede insertar el carácter de control `0x16`.
4. El script crea `android/key.properties` con la ruta, alias y contraseñas locales. No imprime ni pasa las contraseñas como argumentos:

   `F7:A0:AF:0D:E6:A5:B7:61:00:DC:B0:48:87:C1:DB:09:F5:94:90:DE:28:32:73:69:FC:BD:6B`

`android/key.properties`, el keystore y cualquier archivo `.jks` están excluidos de Git. No colocar contraseñas en código, logs, documentación versionada o GitHub.

La validación de las contraseñas la realiza Gradle durante la compilación release. La huella se verifica después sobre el AAB generado, independientemente del idioma de `keytool`.

### Resolución definitiva de la configuración

El problema se originó por una configuración local defectuosa: `storeFile` había quedado serializado como `C\::/Keys/...` y las contraseñas contenían un carácter de control `0x16`, producido al pegar con `Ctrl+V` en el prompt oculto de Windows PowerShell 5.1. El script ahora escribe la ruta literal `C:/Keys/...`, solicita una única contraseña y su confirmación, valida caracteres de control y escapa únicamente los valores de contraseña según Java Properties.

## Artefactos validados

- APK QA: `APK_QA/prestazo.apk`
- APK de build: `build/app/outputs/flutter-apk/app-release.apk`
- AAB de build: `build/app/outputs/bundle/release/app-release.aab`
- APK validado con `apksigner` usando firma APK v2.
- AAB validado con `keytool -printcert -jarfile`.
- Certificado de ambos: `F7:A0:AF:0D:E6:A5:B7:61:00:DC:B0:48:87:C1:DB:09:F5:94:90:DE:28:32:73:69:FC:BD:6B`.

Para futuras compilaciones, conservar el flujo:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\configure_release_signing.ps1
powershell -ExecutionPolicy Bypass -File .\tools\diagnose_release_signing.ps1
flutter build apk --release
flutter build appbundle --release
```

Antes de entregar un APK, verificarlo con `apksigner` y copiarlo únicamente después a `APK_QA\prestazo.apk`. No incrementar la versión, cambiar el keystore ni publicar automáticamente.

## Compilación release

Con la configuración local creada:

```powershell
flutter build appbundle --release
```

La salida esperada es `build/app/outputs/bundle/release/app-release.aab`. Si falta `android/key.properties`, Gradle detiene la compilación; no existe fallback a la firma debug.

## Verificación del AAB antes de subirlo

```powershell
keytool -printcert -jarfile .\build\app\outputs\bundle\release\app-release.aab
```

La huella SHA-256 mostrada debe coincidir exactamente con la autorizada. Esta configuración no publica automáticamente en Google Play.
