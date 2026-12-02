# Inventario de auditoría: idioma y colores

**Fecha:** 2026-11-30  
**Alcance:** aplicación Flutter completa, con revisión pantalla por pantalla bajo `lib/presentation/screens`, además de entrada global, widgets compartidos, constantes de estado, generación de PDF y mensajes que cruzan la capa de presentación.  
**Estado:** auditoría terminada y centralización aplicada; este documento conserva los hallazgos y su trazabilidad.

## Implementación de la centralización

La deuda identificada en este inventario fue aplicada de forma centralizada:

- Los textos visibles confirmados fueron incorporados a `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`, con regeneración de los catálogos.
- Las pantallas, formularios, validaciones, diálogos, estados vacíos, mensajes de error y reportes usan `S.of(context)`.
- Los colores de interfaz usan `AppColors` y/o `Theme.of(context).colorScheme`; se eliminaron colores directos de las pantallas auditadas.
- Los colores dependientes de datos, como categorías y estados, usan el resolvedor central `AppColors.contrastTextOn`.
- Moneda, locale y formato numérico se resuelven mediante las utilidades y el locale activo, sin forzar `es_NI` en pantalla.
- El error global de Flutter quedó localizado y conectado al `colorScheme`.
- Se agregó `test/ui_centralization_guard_test.dart` para impedir nuevos colores directos en pantallas/widgets compartidos y locales forzados en el código de aplicación.

## Estado de verificación

- `flutter analyze --no-pub`: sin problemas.
- Pruebas de localización, contraste, widget y cambio visible de idioma: todas pasan.
- El inventario queda como trazabilidad de los hallazgos originales y como control de regresión para futuras pantallas.

## Objetivo

Identificar:

1. Textos visibles o mensajes de validación hardcodeados que no respetan el idioma seleccionado.
2. Colores hardcodeados, colores de texto o contrastes que no pasan por la paleta centralizada y pueden fallar al cambiar tema, fondo o modo claro/oscuro.

## Criterio de clasificación

- **P1 - Idioma:** texto de interfaz, validación, diálogo, error o contenido generado que no procede del catálogo centralizado.
- **P2 - Color/contraste:** `Colors.*`, `Color(0x...)` o colores de texto sin token central, sin contraste garantizado por una pareja `foreground/background`.
- **Controlado:** el valor procede de `S.of(context)`, `AppColors`, `Theme.of(context).colorScheme` o datos del usuario/negocio. No se considera deuda por sí solo.
- Las claves de estado, rutas, códigos de moneda, nombres introducidos por el usuario y formatos numéricos no son textos traducibles; se registran solo si terminan mostrándose como una etiqueta de interfaz.

## Cobertura de pantallas

Se revisaron las 30 pantallas siguientes; ninguna quedó fuera del inventario.

| # | Pantalla | Archivo | Resultado |
|---:|---|---|---|
| 1 | A cobrar | `lib/presentation/screens/cobrar/cobrar_screen.dart` | P1 confirmado |
| 2 | Detalle de cliente | `lib/presentation/screens/customers/customer_detail_screen.dart` | P2 candidato; P1 controlado |
| 3 | Formulario de cliente | `lib/presentation/screens/customers/customer_form_screen.dart` | P1 confirmado |
| 4 | Lista de clientes | `lib/presentation/screens/customers/customers_screen.dart` | P2 confirmado |
| 5 | Dashboard | `lib/presentation/screens/dashboard/dashboard_screen.dart` | P1 y P2 confirmados |
| 6 | Selección de frecuencia | `lib/presentation/screens/frequencies/payment_frequency_selection_screen.dart` | Sin hallazgo confirmado |
| 7 | Detalle de préstamo | `lib/presentation/screens/loans/loan_detail_screen.dart` | P1 confirmado |
| 8 | Edición de préstamo | `lib/presentation/screens/loans/loan_edit_screen.dart` | P1 confirmado |
| 9 | Formulario de préstamo | `lib/presentation/screens/loans/loan_form_screen.dart` | P1 confirmado |
| 10 | Formulario de pago | `lib/presentation/screens/payments/payment_form_screen.dart` | P1 confirmado |
| 11 | Historial de pagos | `lib/presentation/screens/payments/payment_history_screen.dart` | Sin hallazgo confirmado |
| 12 | Diferencial por moneda | `lib/presentation/screens/reports/currency_differential_report_screen.dart` | P1 y P2 confirmados |
| 13 | Diferencial FX | `lib/presentation/screens/reports/fx_differential_report_screen.dart` | P2 candidato; P1 controlado |
| 14 | Reportes | `lib/presentation/screens/reports/reports_screen.dart` | Sin hallazgo confirmado |
| 15 | Acerca de | `lib/presentation/screens/settings/about_screen.dart` | P2 candidato |
| 16 | Datos de empresa | `lib/presentation/screens/settings/company_settings_screen.dart` | Sin hallazgo confirmado |
| 17 | Selección de país | `lib/presentation/screens/settings/country_selection_screen.dart` | P2 candidato |
| 18 | Selección de moneda | `lib/presentation/screens/settings/currency_selection_screen.dart` | P2 candidato |
| 19 | Categorías de clientes | `lib/presentation/screens/settings/customer_categories_screen.dart` | P2 confirmado |
| 20 | Formato DNI | `lib/presentation/screens/settings/dni_format_screen.dart` | Sin hallazgo confirmado |
| 21 | Formulario de tasa | `lib/presentation/screens/settings/exchange_rate_form_screen.dart` | Sin hallazgo confirmado |
| 22 | Tasas de cambio | `lib/presentation/screens/settings/exchange_rate_screen.dart` | Sin hallazgo confirmado |
| 23 | Política financiera | `lib/presentation/screens/settings/financial_policy_screen.dart` | P1 y P2 confirmados |
| 24 | Configuración monetaria | `lib/presentation/screens/settings/monetary_settings_screen.dart` | Sin hallazgo confirmado |
| 25 | Frecuencias de pago | `lib/presentation/screens/settings/payment_frequencies_screen.dart` | Sin hallazgo confirmado |
| 26 | Planes de pago | `lib/presentation/screens/settings/payment_plans_screen.dart` | Sin hallazgo confirmado |
| 27 | Formulario de plan | `lib/presentation/screens/settings/plan_form_screen.dart` | P1 confirmado |
| 28 | Moneda de reportes | `lib/presentation/screens/settings/report_currency_screen.dart` | P2 candidato |
| 29 | Respaldo programado | `lib/presentation/screens/settings/scheduled_backup_screen.dart` | P2 candidato |
| 30 | Configuración | `lib/presentation/screens/settings/settings_screen.dart` | P1 confirmado |

Además de esas 30 pantallas, se auditó `lib/main.dart`. El conteo corresponde a los 30 archivos `.dart` encontrados bajo `lib/presentation/screens`; también se revisaron sus diálogos, formularios, validadores y estados de error.

## Hallazgos P1: idioma

### P1-01 — Etiquetas de vencimiento

- **Archivo/líneas:** `lib/presentation/screens/cobrar/cobrar_screen.dart:337,340`
- **Evidencia:** `Vence el:` y `Vencido desde:`.
- **Riesgo:** la pantalla permanece parcialmente en español cuando el usuario selecciona inglés.
- **Remediación:** claves con parámetros para estado de vencimiento y fecha, en el catálogo central.

### P1-02 — Formulario de cliente completo

- **Archivo/líneas:** `lib/presentation/screens/customers/customer_form_screen.dart:131-352,442,462,496-499`
- **Evidencia:** etiquetas y hints de nombre, DNI, alias, teléfono, dirección, PIN, día de pago, notas y restricción; validaciones como `El nombre es requerido`, `El DNI es requerido`, errores de máscara y mensajes de DNI duplicado.
- **Riesgo:** gran parte del flujo de alta/edición queda fija en español.
- **Remediación:** catálogo de campos y validaciones parametrizadas; el widget de campo debe recibir únicamente valores localizados.

### P1-03 — Mensaje diagnóstico del dashboard

- **Archivo/línea:** `lib/presentation/screens/dashboard/dashboard_screen.dart:112`
- **Evidencia:** `Detailed conversion error: Missing exchange rate for today. Values may be inaccurate.`
- **Riesgo:** mensaje visible en inglés sin relación con el idioma seleccionado.
- **Remediación:** convertirlo en error de dominio localizado; no mostrar texto de excepción directo.

### P1-04 — Estados de pago y fallback del detalle de préstamo

- **Archivo/línea:** `lib/presentation/screens/loans/loan_detail_screen.dart:418`
- **Evidencia:** `Pago Completo` y `Pago Parcial`.
- **Riesgo:** el estado cambia visualmente entre idiomas según el origen del texto.
- **Remediación:** mapear estados a claves l10n, no a strings.

### P1-05 — Edición de préstamo

- **Archivo/líneas:** `lib/presentation/screens/loans/loan_edit_screen.dart:69,237,240,276,286,295-296,489,527`
- **Evidencia:** préstamo no encontrado, `Capital Original`, `Requerido`, `Tasa de Interés Mensual (%)`, `Recalculará intereses`, `Tasa inválida`, `Máximo 100%`, `Informativa - no afecta los ciclos de cobro` y `Sin fecha fin`.
- **Riesgo:** títulos, ayudas y validaciones permanecen en español.
- **Remediación:** claves l10n para todos los labels, helper texts, validadores y estados de fecha.

### P1-06 — Formulario de préstamo

- **Archivo/líneas:** `lib/presentation/screens/loans/loan_form_screen.dart:464,473,483,792,818,947,1127,1142,1201,1207`
- **Evidencia:** `Cargando tasa...`, `Puede editar la tasa manualmente`, `Tasa del día aplicada al préstamo`, `Restringido por Plan`, `Moneda Base`, `Sin fecha fin` y validaciones de fecha y límites mínimo/máximo.
- **Riesgo:** el flujo principal de creación de préstamos mezcla contenido localizado con contenido fijo.
- **Remediación:** catálogo central y mensajes parametrizados para importes, fechas y moneda.

### P1-07 — Formulario de pago

- **Archivo/líneas:** `lib/presentation/screens/payments/payment_form_screen.dart:1264,1837,2174,2221`
- **Evidencia:** `Recuperación de Capital`, `Pago Completo`, `Pago Parcial`, mensaje de tasa oficial/utilidad cambiaria y `Cobrar al Cliente`.
- **Riesgo:** el pago puede mostrar textos distintos al idioma de la aplicación.
- **Remediación:** mover conceptos contables, estados y mensaje FX a l10n con placeholders.

### P1-08 — Reporte de diferencial por moneda

- **Archivo/líneas:** `lib/presentation/screens/reports/currency_differential_report_screen.dart:152,195-196,211,238,309`
- **Evidencia:** `Los préstamos activos no tienen tasas de cambio aplicadas`, `Ganancia Cambiaria`, `Pérdida Cambiaria`, `${items.length} préstamos con diferencial`, `Préstamo #...` y `Tasa Actual`.
- **Riesgo:** la tarjeta y el detalle del reporte no son completamente traducibles. La cadena de pérdida aparece además con codificación incorrecta (`PÃ©rdida Cambiaria`).
- **Remediación:** claves con pluralización y términos de ganancia/pérdida; corregir la codificación del recurso fuente.

### P1-09 — Política financiera

- **Archivo/línea:** `lib/presentation/screens/settings/financial_policy_screen.dart:487`
- **Evidencia:** `Guardando...` y `Guardar Configuración`.
- **Riesgo:** el botón cambia de estado en español dentro de una pantalla que sí tiene catálogo.
- **Remediación:** usar estados de acción localizados.

### P1-10 — Formulario de plan

- **Archivo/líneas:** `lib/presentation/screens/settings/plan_form_screen.dart:313,373`
- **Evidencia:** `${f.daysInterval} días` y `Ej: 10`.
- **Riesgo:** la frecuencia y el placeholder quedan en español.
- **Remediación:** clave de unidad de días y hint localizado.

### P1-11 — Configuración y eliminación de datos

- **Archivo/líneas:** `lib/presentation/screens/settings/settings_screen.dart:1550-1560,1580,1611,1648,1798,2182`
- **Evidencia:** títulos y descripciones de borrar pagos/préstamos/clientes, advertencia de respaldo, fallo de respaldo, título genérico `Error`, lista `Sistema/Español/English` y `Seleccionar carpeta para respaldos`.
- **Riesgo:** son diálogos críticos; un usuario puede confirmar una acción viendo partes en otro idioma.
- **Remediación:** catálogo de diálogos de mantenimiento con placeholders; nombres visibles de idioma centralizados como metadatos de locale.

### P1-12 — Entrada global de error

- **Archivo/línea:** `lib/main.dart:40`
- **Evidencia:** `Error de Aplicación`.
- **Riesgo:** el error de arranque ignora el locale actual y no usa el catálogo.
- **Remediación:** pantalla/estado de error global localizado, con fallback técnico separado del mensaje al usuario.

### P1-13 — Mensajes de error crudos que cruzan la UI

- **Archivos/líneas principales:** `customers_screen.dart:166`, `dashboard_screen.dart:260-262`, `exchange_rate_form_screen.dart:190`, y varios manejadores que interpolan `$e`.
- **Evidencia:** se muestran directamente `state.error`, excepciones o `e.toString()`.
- **Riesgo:** aunque la etiqueta `Error` esté localizada, la excepción puede estar en español, inglés o lenguaje técnico.
- **Remediación:** normalizador central `AppFailure -> localized message`; la UI no debe pintar excepciones sin traducir.

## Hallazgos P2: color y contraste

### P2-01 — Fallback de color para texto de categoría

- **Archivo/líneas:** `lib/presentation/screens/customers/customers_screen.dart:337-341`
- **Evidencia:** `Color(0xFFF5F5F5)` y `Color(0xFF212121)` como color del texto según luminancia.
- **Riesgo:** el cálculo no usa la pareja de tokens central ni una función única de contraste; puede divergir del sistema de tema.
- **Remediación:** centralizar `AppColorResolver.onColor(color)` con contraste WCAG y tests.

### P2-02 — Naranja de uso de capital

- **Archivo/línea:** `lib/presentation/screens/dashboard/dashboard_screen.dart:238`
- **Evidencia:** `Color(0xFFFF9800)`.
- **Riesgo:** color no catalogado y sin variante dark/foreground asociado.
- **Remediación:** agregar token semántico de warning/critical usage con `onColor` central.

### P2-03 — Textos blancos sobre tarjetas del reporte de moneda

- **Archivo/líneas:** `lib/presentation/screens/reports/currency_differential_report_screen.dart:198,205,213`
- **Evidencia:** `Colors.white70` y `Colors.white` sobre un gradiente.
- **Riesgo:** el contraste depende del gradiente y no de una pareja central validada.
- **Remediación:** token `onAccent/onStatus` y gradiente con contrato de contraste; test de luminancia sobre los extremos del gradiente.

### P2-04 — Textos blancos sobre tarjeta FX

- **Archivo/líneas:** `lib/presentation/screens/reports/fx_differential_report_screen.dart:486,491,498`
- **Evidencia:** icono y textos `Colors.white/white70` sobre gradiente verde.
- **Riesgo:** mismo riesgo de contraste no centralizado.
- **Remediación:** reutilizar el componente semántico de tarjeta de resultado.

### P2-05 — Encabezados de selección de país/moneda

- **Archivos/líneas:** `country_selection_screen.dart:56,59,69-81`; `currency_selection_screen.dart:71,74,84-94`.
- **Evidencia:** varios `Colors.white`, opacidades blancas y `fillColor` blanco translúcido.
- **Riesgo:** la UI usa colores absolutos; si el color primario o el modo cambia, el contraste no se verifica centralmente.
- **Remediación:** tokens `onPrimary`, `primarySurfaceOverlay`, `onPrimaryMuted` y componente compartido de encabezado con buscador.

### P2-06 — Encabezados de moneda de reportes y respaldo programado

- **Archivos/líneas:** `report_currency_screen.dart:144,147,164,167,280`; `scheduled_backup_screen.dart:130,133,273`.
- **Evidencia:** `Colors.white` para texto/iconos/foreground sobre `AppColors.primary`.
- **Riesgo:** aunque hoy el contraste es aceptable, queda duplicado fuera del contrato de tema.
- **Remediación:** usar `Theme.of(context).colorScheme.onPrimary` o token equivalente de AppColors.

### P2-07 — Categorías de clientes

- **Archivo/líneas:** `lib/presentation/screens/settings/customer_categories_screen.dart:95,192-193`
- **Evidencia:** blanco fijo sobre color dinámico de categoría y fallback `Colors.blue`.
- **Riesgo:** las categorías son configurables; un color elegido por el usuario puede producir texto ilegible.
- **Remediación:** resolver foreground automáticamente; reemplazar `Colors.blue` por token de selección y validar contraste al guardar.

### P2-08 — Acerca de

- **Archivo/líneas:** `lib/presentation/screens/settings/about_screen.dart:29,33`
- **Evidencia:** fondo `Colors.white` y sombra `Colors.black.withValues(...)`.
- **Riesgo:** valores absolutos dentro de una pantalla que soporta dark mode.
- **Remediación:** usar `surface/surfaceElevated` y sombra semántica de tema.

### P2-09 — Colores de SnackBar de política financiera

- **Archivo/líneas:** `lib/presentation/screens/settings/financial_policy_screen.dart:97,107`
- **Evidencia:** `Colors.green` y `Colors.red`.
- **Riesgo:** no usan la paleta semántica ni sus colores `on*`.
- **Remediación:** `AppColors.success/danger` más `onSuccess/onDanger`, con componente de feedback común.

## Superficies compartidas y fuera de pantalla

### Entrada y widgets globales

- `lib/main.dart:32,37,47`: `Colors.white` y `Colors.red`, además de `Error de Aplicación`; se incluyen en P1-12 y deben pasar por una pantalla de error global localizada y tokens de feedback.
- `lib/core/constants/app_status.dart:77,81`: `Color(0xFF757575)` y `Color(0xFFF57F17)`; son colores semánticos de estado y deben quedar dentro de `AppColors`/resolver central.
- `lib/core/theme/app_theme.dart:300,309`: `Colors.grey` y gris translúcido en estados de iconos/bordes; deben ser tokens del tema.
- `lib/core/widgets/premium_effects.dart`, `arc_sidebar.dart`, `clean_premium_nav_bar.dart` y `app_card.dart`: usan negro/blanco/transparencias para sombras, overlays y superficies decorativas. No son todos errores funcionales, pero deben pasar por una revisión visual central para garantizar dark mode y contraste.

### PDF

- `lib/services/pdf_generator_service.dart` usa `PdfColors` porque genera un documento fuera del árbol Flutter. Los textos visibles se encuentran mayoritariamente en `s`/catálogo.
- La paleta PDF debe permanecer separada de `AppColors`, pero debe documentarse como contrato propio; no debe confundirse con colores de pantalla.

## Falsos positivos descartados

- Símbolos `-`, `−`, números de opciones y separadores de fecha no son textos traducibles.
- Códigos de moneda, nombres de moneda proporcionados por la biblioteca, números de préstamo, nombres de clientes, nombres de categorías y nombres de archivos son datos, no literales de idioma.
- Claves internas como `ACTIVE`, `MONTHLY`, `PAYMENTS` y rutas de navegación no deben traducirse; sí debe traducirse cualquier etiqueta que se derive de ellas.
- `AppColors.*`, `Theme.of(context).colorScheme.*` y llamadas `S.of(context).*` se consideran controladas, aunque algunos componentes todavía necesitan un contrato de contraste más explícito.

## Priorización para la implementación posterior

1. **P1 primero:** extraer todos los textos confirmados a ARB, generar catálogo, reemplazar mensajes de excepción directos por un normalizador central y agregar pluralización/parámetros.
2. **P2 segundo:** crear un resolvedor central de foreground/background y tokens de overlay; eliminar `Colors.*`/`Color(0x...)` de pantallas y estados semánticos.
3. Crear pruebas estáticas que fallen si aparecen literales de UI o colores directos en `lib/presentation/screens`.
4. Crear pruebas de integración por locale para cada ruta, incluyendo validaciones, diálogos, SnackBars, estados vacíos/error y reportes.
5. Ejecutar pruebas de contraste en modo claro y oscuro, incluyendo tarjetas con color dinámico de categorías y gradientes.
6. Repetir esta auditoría automáticamente en CI antes de permitir el merge a `develop` y posteriormente a `main`.

## Segunda auditoría de cierre

Se repitió la revisión sobre todo `lib/` y `test/`, incluyendo pantallas, widgets compartidos, diálogos reutilizables, utilidades, servicios de validación, reportes, PDF y catálogos.

Hallazgos corregidos durante esta auditoría:

- `core/utils/formatters.dart` mantenía locale `es_NI` y textos relativos en español; al no tener usos activos, fue retirado junto con su exportación obsoleta.
- `core/constants/app_strings.dart` era un catálogo paralelo en español sin usos activos; fue retirado para evitar una segunda fuente no localizada.
- `core/widgets/app_dialogs.dart` tenía defaults como `Cancelar`, `Aceptar`, `Cargando...` y mensajes de eliminación en español; ahora resuelve esos valores mediante `S.of(context)`.
- Los fallbacks monetarios visibles usan `CurrencyUtils` y el código de moneda activo; se eliminó el fallback directo `$` del formulario de préstamos.
- Los defaults monetarios de widgets, dashboard y selección de moneda quedaron centralizados en `CurrencyUtils`.
- Se regeneraron los catálogos ES/EN y se validó que mantengan las mismas claves.

Resultados de control:

- No quedan literales `es_NI` en el código de aplicación fuera de los catálogos/pruebas controladas.
- No quedan colores Flutter directos en pantallas ni widgets compartidos; `AppColors` es la fuente central.
- `PdfColors` queda aislado al generador PDF, que es una superficie documental distinta.
- Los textos de logs internos y claves de negocio no se consideran UI; no se presentan al usuario.
- `flutter analyze --no-pub`: sin problemas.
- Pruebas de guardas de centralización, catálogos, contraste claro/oscuro, widgets y cambio visible de idioma: 11 pasan.

## Conclusión de la auditoría

Los puntos 1 y 2 quedan cerrados en el código y con controles de regresión automatizados. La validación visual final en dispositivo sigue siendo necesaria para detectar combinaciones de datos o tamaños de pantalla que no puedan demostrarse por análisis estático; cualquier nueva pantalla deberá pasar las guardas antes de entrar a `develop`.
