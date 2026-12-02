# Estado de refactorizaciÃ³n del lÃ­mite de 300 lÃ­neas

## Evidencia vigente

- Alcance: archivos `*.dart` bajo `lib/`, excluyendo `lib/l10n/` por ser cÃ³digo generado.
- Conteo final: **0 archivos** superan 300 lÃ­neas.
- Archivos que tienen exactamente 300 lÃ­neas cumplen la regla.
- AnÃ¡lisis estÃ¡tico focalizado: **sin errores**.
- RegresiÃ³n ejecutada: **14 pruebas aprobadas** en centralizaciÃ³n UI, localizaciÃ³n, contraste y widgets.

## Refactorizaciones estructurales de esta ronda

Se extrajeron operaciones de respaldo, cÃ¡lculo de deuda, estadÃ­sticas de prÃ©stamos, datos del reporte cambiario, widgets de clientes, campos de empresa, vista y vista previa de polÃ­tica financiera, manteniendo la API y el comportamiento existentes.

## Criterio de cierre

El punto queda cerrado: `tools/check_max_dart_lines.ps1` reporta cero y las 14 pruebas de regresiÃ³n pasan.
