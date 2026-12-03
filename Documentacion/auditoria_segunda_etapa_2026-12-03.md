# Auditoría y ejecución de la segunda etapa

Fecha: 2026-12-03

## Alcance auditado

- Se revisaron los selectores y desplegables de moneda bajo `lib/features`, `lib/core` y `lib/presentation`.
- Se revisaron las salidas monetarias de la UI buscando `toStringAsFixed`, formateadores locales y montos sin agrupación.
- Se revisaron los archivos Dart de UI buscando corrupción UTF-8 (`Ã`, `Â`, `â` y `�`).
- Se revisaron los colores estáticos del flujo de registrar pago, incluyendo la fila `Total aplicado` en modo oscuro.

## Correcciones aplicadas

1. `CurrencyPickerField` centraliza el selector de monedas con buscador y reemplaza el desplegable inicial de `CurrencyCalculatorModal`.
2. `CurrencyUtils.formatAmount` centraliza separadores de miles, decimales y precisión por moneda. Los montos visibles auditados fueron migrados a esta fuente única.
3. Se corrigieron los textos con codificación dañada en la UI completa auditada. La búsqueda final no reporta marcadores de mojibake.
4. `Total aplicado` y las filas de asignación de pagos usan `ColorScheme`, por lo que el color cambia correctamente con el tema claro/oscuro y no depende de `AppColors.primary` claro.

## Verificación

- Análisis Dart inicial: sin errores.
- Análisis Dart posterior a los cambios: sin errores.
- La regla de 300 líneas continúa cumplida para los archivos mantenibles de `lib`; los archivos generados de `lib/l10n` quedan excluidos según la auditoría de la primera etapa.
- Se añadió `test/second_stage_audit_test.dart` para validar el formateo monetario centralizado.
