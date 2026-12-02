# Auditoría de cierre de idioma y contraste — segunda repetición

**Fecha:** 2026-11-30  
**Alcance:** 30 pantallas, widgets compartidos, modales, tema, localización, servicios con salida visible y generación de PDF.

## Hallazgos corregidos en esta repetición

1. `PaymentService` contenía mensajes de negocio en español. Se reemplazaron por códigos estables (`PaymentMessageCodes`) para impedir que la capa de dominio imponga un idioma.
2. El PDF tenía encabezados `Concepto`, `Monto` y `Otros/Fees` quemados. Se agregaron claves ARB para encabezados y conceptos del reporte.
3. Se agregaron guardas automatizadas para detectar colores directos en todo `lib/`, exceptuando únicamente la fuente central de tokens y colores específicos del PDF.
4. Se agregaron guardas para impedir que regresen mensajes españoles en `PaymentService` o encabezados fijos en el generador PDF.
5. Se amplió el inventario con todos los widgets compartidos, modales, tema, localización, navegación y servicios visibles.

## Resultado de búsqueda estática

- Pantallas auditadas: **30/30**.
- Literales visibles directos restantes: solo valores numéricos, símbolos matemáticos, valores dinámicos y composiciones que ya usan `S.of(context)`/`l10n`.
- Mensajes de dominio fuera de l10n: **0** en `PaymentService`; ahora son códigos internos.
- Encabezados fijos del PDF detectados: **0**.
- Locales forzados en UI: **0**.
- Colores `Colors.*` o `Color(0x...)` fuera de tokens centrales: **0** según la guarda automatizada.
- Catálogos ES/EN con claves distintas: **0**.
- Tokens de texto claro/oscuro sin contraste WCAG AA: **0** en la prueba de contraste.

## Verificación ejecutada

La suite dirigida pasó completamente:

```text
flutter test test/ui_centralization_guard_test.dart \
  test/localization_integrity_test.dart \
  test/theme_contrast_test.dart \
  test/widget_test.dart

13 tests passed
```

Incluye render de la aplicación, cambio visible de idioma, integridad de catálogos, ausencia de locales forzados, ausencia de colores directos y contraste claro/oscuro.

## Criterio de cierre

Los puntos 1 y 2 quedan cerrados a nivel de código y controles automatizados. No se debe promover a `main` sin ejecutar también QA en dispositivo para español/inglés, tema claro/oscuro, tamaño de texto accesible, datos vacíos y datos con colores configurables. Esa validación de dispositivo no puede ser sustituida por análisis estático.

La regla independiente de máximo 300 líneas sigue documentada en `Documentacion/auditoria_limite_300_lineas.md` y no forma parte del cierre de idioma/contraste.
