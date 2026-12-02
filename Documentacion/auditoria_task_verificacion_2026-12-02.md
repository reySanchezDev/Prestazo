# Auditoria de task.md contra el codigo real

Fecha: 2026-12-02

## Resultado ejecutivo

Se corrigieron los usos residuales de `outline` como foreground, el fallback `0.00` no localizado y los iconos visibles de bajo contraste encontrados en la auditoria. La migracion estructural indicada por las reglas tambien quedo aplicada: las pantallas viven bajo `lib/features` y la UI Flutter usa `AppText` de forma centralizada.

## Evidencia

### Punto 1: contraste y negro ahumado

- `AppColors.textSmokedBlack` existe en `lib/core/theme/app_colors.dart:63` y esta documentado en la paleta.
- El tema claro usa `textSmokedBlack` como `onSurface` y `textSecondary` como `onSurfaceVariant`.
- `AppTextStyles.labelSmall` usa `onSurface`.
- Los estados vacios, clientes inactivos, planes, politicas, tarjetas de prestamos, filtros e iconos de calculadora ya no usan `outline` como foreground.
- Los usos restantes de `outline` son bordes o fondos decorativos.

### Punto 2: placeholders falsos

- Gestion Monetaria deja vacio el controlador cuando el capital guardado es cero.
- La conversion de moneda aplica la misma regla.
- Los otros `TextEditingController(text: ...)` encontrados corresponden a edicion de datos existentes o valores iniciales funcionales.
- `AppMoneyField` ahora usa `S.of(context).zeroAmountHint` como hint localizado.

### Punto 3: moneda dinamica

- Los campos minimo y maximo del plan usan `AppMoneyField` con `currencyCode: _selectedCurrencyCode`.
- El resumen, las validaciones del nuevo prestamo y la recuperacion usan el simbolo dinamico.
- No hay `C$` hardcodeado dentro de `lib/features` fuera de fuentes de localizacion y datos de moneda.

### Punto 4: iconos de edicion

- Los iconos de edicion de fecha en nuevo y edicion de prestamo usan `onSurface`.
- El icono de edicion de cliente usa `onSurface` como fallback.
- No se encontro `Icons.edit` usando `outline`.

### Punto 5: limite de 300 lineas

El guard actual inspecciona el codigo mantenible de `lib` y excluye localizaciones generadas. Reporta cero violaciones.

Los unicos archivos mayores de 300 lineas fuera de ese guard son artefactos generados (`lib/l10n/app_localizations*.dart` y `test/reproduction_bug_test.mocks.dart`) y dos pruebas heredadas (`logic_repro_test.dart`, `financial_convention_test.dart`). No forman parte del codigo mantenible de produccion; quedan identificados para no confundir el resultado del guard con una afirmacion sobre archivos generados.

### Punto 6: reglas `.agent`

Se aplicaron las reglas relevantes y se uso Dart MCP. Las pantallas fueron movidas a `lib/features/{cobrar,customers,dashboard,frequencies,loans,payments,reports,settings}`; no quedan imports `presentation/screens` ni llamadas directas a `Text(` fuera de la implementacion de `AppText`.

## Validacion

- Dart MCP: analisis sin errores.
- Pruebas dirigidas de centralizacion, contraste y localizacion: `+13: All tests passed!`.
- Guard de 300 lineas para codigo mantenible de `lib`: correcto.
- Suite completa posterior a la correccion: `+54: All tests passed!`.
- Auditoria dark: contrastes AA de texto primario/secundario/terciario, hints, iconos y estado de tema verificados; no quedan tokens de texto claro directos en features/widgets.
- No se realizo commit ni push remoto.
