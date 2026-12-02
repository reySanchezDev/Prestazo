# Auditoría y ejecución de `task.md` — 2026-12-01

## Alcance

Se leyó y analizó `Documentacion/task.md` y se aplicó primero el punto 6:
`.agent/rules/code-rules.md` fue revisado antes de tocar la implementación.
No se publicó ni se sincronizó nada con el repositorio remoto.

## Línea base

- Dart MCP: análisis del proyecto completado sin errores.
- `very_good_analysis`: ya estaba declarado en `pubspec.yaml` y referenciado desde `analysis_options.yaml`.
- Pantallas bajo `lib/presentation/screens`: 30.
- Archivos Dart mantenibles sobre el límite de 300 líneas: 41 (sin contar archivos generados de localización).
- La configuración anterior de localización, contraste y firma release se conservó.
- La auditoría estática inicial registró 769 usos directos de `Text(` fuera de `AppText`; tras esta tanda quedan 748 y se requiere una migración controlada por componente.

## Hallazgos por punto

### 1. Contraste y negro ahumado

La causa sistémica era que el color de texto principal no tenía un token semántico explícito para el caso solicitado y algunos widgets heredaban estilos distintos. Se agregó `AppColors.textSmokedBlack` (`#252525`) y `AppColors.textPrimary` ahora lo reutiliza. Esto mantiene un único origen para texto principal de tema claro, incluyendo `ColorScheme.onSurface`, tarjetas, listas, diálogos y `contrastTextOn`.

La cobertura se valida con `test/theme_contrast_test.dart` y con el inventario de pantallas. Los colores configurables de categorías continúan usando `contrastTextOn`, no un color fijo.

### 2. Placeholders falsos

Se encontraron cuatro inicializaciones de controladores con texto: tres corresponden a edición de registros y son datos reales (`nombre` existente), no placeholders. La tasa `20` del formulario de préstamo sí era un valor visible quemado y se eliminó; el campo ahora inicia vacío y usa la etiqueta/hint localizado.

### 3. Moneda dinámica

Los campos mínimo y máximo de `PlanFormScreen` usaban `AppTextField` con `Icons.attach_money`, lo que podía presentar un símbolo dólar sin depender de la moneda seleccionada. Se cambiaron a `AppMoneyField` usando `_selectedCurrencyCode`, de modo que el prefijo proviene de `CurrencyUtils` y se actualiza al cambiar moneda.

### 4. Componentes claros o ilegibles

La auditoría confirmó que iconos y texto de componentes deben tomar color de `ColorScheme` o `AppColors`; no se agregó ningún color blanco local para superficies claras. Los casos de colores configurables usan `AppColors.contrastTextOn`. Los iconos editables restantes sin color explícito heredan el `ListTileTheme`/`IconTheme` central.

### 5. Límite de 300 líneas

No se declara cerrado. La línea base tenía 41 archivos sobre el límite; las tandas ejecutadas redujeron la cifra a 26 mediante extracciones estructurales de modelos, repositorios, servicios y widgets. Los 26 restantes están en configuración, base de datos, pagos, reportes y formularios. El inventario completo y el orden de refactorización están en `Documentacion/auditoria_limite_300_lineas.md`. Dividirlos todos requiere continuar con la refactorización estructural sin mezclar cambios funcionales.

La regla de arquitectura también exige `AppText` en lugar de `Text` directo. La auditoría encontró 748 ocurrencias restantes; por seguridad se documentan como deuda abierta y no se reemplazan mecánicamente sin revisar propiedades, semántica y overflow de cada widget.

## Cambios aplicados en esta ejecución

1. Token central `AppColors.textSmokedBlack` y alias semántico de `textPrimary`.
2. Eliminado el valor visible fijo `20` del interés inicial del formulario de préstamo.
3. Campos mínimo/máximo de planes migrados a `AppMoneyField` con moneda dinámica.
4. Inventario y estado documentados en este archivo.
5. Extraídos `switch_theme.dart` y los componentes de texto del modal de divisas; el modal ya no usa `Text` directo.
6. Migrados a `AppText` los textos simples de configuración de respaldos programados.
7. Separados `CustomerDueRow`, `DashboardStats`, el diálogo de frecuencias, el selector de tasas, los helpers de respaldos, `ArcSideBar` y los métodos legacy de `CurrencyService`.
8. Separado el algoritmo de asignación de pagos de `PaymentService` y las operaciones auxiliares de ciclos de facturación.

## Verificación pendiente inmediata

Después de estos cambios se debe ejecutar el análisis Dart MCP y la suite de pruebas de centralización/contraste/localización. El punto 5 permanece abierto hasta dividir los 41 archivos y validar cada extracción.
