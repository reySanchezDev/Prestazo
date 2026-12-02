# Inventario de pantallas y componentes de Prestazo

**Fecha de levantamiento:** 2026-11-30  
**Fuente:** `lib/presentation/router.dart`, `lib/presentation/screens/**` y widgets compartidos.  
**Cobertura:** 30 archivos de pantalla. Este documento es el inventario funcional y estructural inicial; el inventario posterior podrá ampliar cada fila con cada widget, propiedad, callback y dependencia.

## Convenciones

- **Estado:** Riverpod, carga, vacío, error y refresco.
- **Entrada:** formularios, selectores, filtros y validaciones.
- **Salida:** navegación, persistencia, diálogos, SnackBars, reportes o PDF.
- Los textos visibles deben provenir de `S.of(context)`/`l10n`.
- Los colores deben provenir de `AppColors` o `Theme.of(context).colorScheme`.

## Pantallas

| # | Pantalla / archivo | Ruta o entrada | Componentes y responsabilidades principales |
|---:|---|---|---|
| 1 | Dashboard — `dashboard/dashboard_screen.dart` | `/dashboard` | Resumen financiero, tarjetas KPI, conversión monetaria, estados de carga/error y navegación a reportes. |
| 2 | A cobrar — `cobrar/cobrar_screen.dart` | `/cobrar` | Lista filtrable de clientes/cobros, estados de vencimiento, refresco y detalle de cobro. |
| 3 | Clientes — `customers/customers_screen.dart` | `/customers` | Lista, búsqueda/filtros, estados vacío/error, activar/desactivar y navegación a alta/detalle. |
| 4 | Detalle de cliente — `customers/customer_detail_screen.dart` | `/customer/:id` | Datos del cliente, préstamos asociados, acciones de edición, estado y diálogos de confirmación. |
| 5 | Formulario de cliente — `customers/customer_form_screen.dart` | `/customer/new`, `/customer/:id/edit` | Campos de identidad/contacto, DNI, PIN, validaciones, guardado y feedback. |
| 6 | Formulario de préstamo — `loans/loan_form_screen.dart` | `/customer/:customerId/loan/new` | Capital, moneda, plan/frecuencia, fechas, tasa, restricciones y creación de préstamo. |
| 7 | Detalle de préstamo — `loans/loan_detail_screen.dart` | `/loan/:id` | Resumen, ciclos, pagos, estados, acciones de edición/eliminación y generación de recibos. |
| 8 | Edición de préstamo — `loans/loan_edit_screen.dart` | `/loan/:id/edit` | Edición controlada, recálculo, validaciones de tasa/fecha y guardado. |
| 9 | Formulario de pago — `payments/payment_form_screen.dart` | `/payment/new` | Selección de cliente/préstamo, cálculo de distribución, pago normal/recuperación, confirmaciones y feedback. |
| 10 | Historial de pagos — `payments/payment_history_screen.dart` | `/payments` | Listado de pagos, filtros, estados vacío/error y navegación a recibos. |
| 11 | Selección de frecuencia — `frequencies/payment_frequency_selection_screen.dart` | Navegación interna | Selector de frecuencia usado por formularios de préstamo. |
| 12 | Reportes — `reports/reports_screen.dart` | `/reports` | Menú de reportes, filtros de periodo/moneda y navegación a reportes específicos. |
| 13 | Diferencial por moneda — `reports/currency_differential_report_screen.dart` | `/settings/currency-differential` | Cálculo, tarjetas de ganancia/pérdida, lista de préstamos y exportación. |
| 14 | Diferencial FX — `reports/fx_differential_report_screen.dart` | Navegación de reportes | Resumen de diferencial cambiario, estados, gradientes semánticos y exportación PDF. |
| 15 | Configuración — `settings/settings_screen.dart` | `/settings` | Menú de configuración, idioma, respaldo/restauración, limpieza de datos y navegación a ajustes. |
| 16 | Empresa — `settings/company_settings_screen.dart` | `/settings/company` | Datos de empresa, branding, logo y persistencia de configuración. |
| 17 | Acerca de — `settings/about_screen.dart` | `/settings/about` | Información de la aplicación, versión y enlaces informativos. |
| 18 | País — `settings/country_selection_screen.dart` | `/settings/country-selection` | Búsqueda y selección de país con encabezado y lista. |
| 19 | Moneda — `settings/currency_selection_screen.dart` | `/settings/currency-selection` | Selección de moneda, símbolo/código y búsqueda. |
| 20 | Configuración monetaria — `settings/monetary_settings_screen.dart` | `/settings/monetary` | Moneda base, tasas, restricciones y navegación a selectores. |
| 21 | Moneda de reportes — `settings/report_currency_screen.dart` | `/settings/report-currency` | Selección de moneda de presentación y persistencia. |
| 22 | Tasas de cambio — `settings/exchange_rate_screen.dart` | `/settings/exchange-rates` | Lista de tasas, eliminación y navegación a alta/edición. |
| 23 | Formulario de tasa — `settings/exchange_rate_form_screen.dart` | `/settings/exchange-rates/new`, `/:id` | Alta/edición de tasa, fecha, moneda y validación. |
| 24 | Categorías de clientes — `settings/customer_categories_screen.dart` | `/settings/customer-categories` | CRUD de categorías, color configurable, contraste dinámico y confirmación de eliminación. |
| 25 | Formato DNI — `settings/dni_format_screen.dart` | `/settings/dni-format` | Configuración de máscara y validación de DNI. |
| 26 | Política financiera — `settings/financial_policy_screen.dart` | Navegación interna | Capital de trabajo, límites, reglas y guardado. |
| 27 | Frecuencias de pago — `settings/payment_frequencies_screen.dart` | `/settings/payment-frequencies` | CRUD de frecuencias, intervalos, validación y protección de registros en uso. |
| 28 | Planes de pago — `settings/payment_plans_screen.dart` | `/settings/payment-plans` | Lista, activación/desactivación, eliminación y navegación a formularios. |
| 29 | Formulario de plan — `settings/plan_form_screen.dart` | `/settings/payment-plans/add`, `/edit/:id` | Nombre, intervalos, cuotas, rangos, interés y persistencia. |
| 30 | Respaldo programado — `settings/scheduled_backup_screen.dart` | `/settings/scheduled-backup` | Frecuencia, hora, retención, carpeta y persistencia de respaldos. |

## Componentes transversales auditados

- `lib/core/widgets/app_dialogs.dart`: confirmaciones, error, éxito, información, carga y eliminación.
- `lib/core/widgets/app_state_widgets.dart`: estados vacío, carga y error; el título de error se resuelve con localización si no se proporciona.
- `lib/core/widgets/app_text_field.dart`, `money_display.dart`, tarjetas y navegación: entrada, moneda, tipografía y estados visuales.
- `lib/core/theme/app_colors.dart`, `app_theme.dart`, `app_typography.dart`: tokens de color, superficies, foreground y contraste.
- `lib/core/localization/locale_provider.dart` y `lib/l10n/*.arb`: locales soportados y catálogo central.
- `lib/presentation/router.dart` y `shell_screen.dart`: rutas, shell y navegación principal.
- `lib/services/pdf_generator_service.dart`: contenido PDF localizado y colores PDF aislados de la UI Flutter.

## Control de mantenimiento

Cada nueva pantalla debe agregar una fila aquí, una ruta o entrada documentada, pruebas de idioma/contraste cuando corresponda y pasar `flutter analyze` más las pruebas de centralización. Este inventario no reemplaza la inspección manual en dispositivo: esa verificación sigue siendo necesaria para confirmar textos dinámicos provenientes de datos reales, tamaños extremos y contraste percibido.

## Inventario ampliado de componentes

### Widgets compartidos (`lib/core/widgets`)

| Archivo | Componentes declarados | Uso |
|---|---|---|
| `app_button.dart` | `AppButton`, `AppButtonVariant`, `AppButtonSize` | Botones con variantes, tamaños y estados de carga. |
| `app_card.dart` | `AppCard`, `AppStatCard` | Contenedores de contenido y tarjetas de indicadores. |
| `app_dialogs.dart` | Diálogos de confirmación, error, éxito, información, carga y eliminación | Superficie central para acciones modales y textos localizados. |
| `app_info_dialog.dart` | `AppInfoDialog` | Diálogos informativos con contenido configurable. |
| `app_state_widgets.dart` | `AppEmptyState`, `AppLoading`, `AppError` | Estados vacío, carga y error reutilizables. El título de error usa el locale activo por defecto. |
| `app_text.dart` | `TextVariant`, `AppText` | Tipografía semántica centralizada. |
| `app_text_field.dart` | `AppTextField`, `AppMoneyField`, `AppSearchField` | Entradas de texto, moneda y búsqueda. |
| `arc_sidebar.dart` | `ArcSideBar`, `ArcSideBarItem`, `_ArcClipper` | Navegación lateral y efecto visual de recorte. |
| `clean_premium_nav_bar.dart` | `CleanPremiumNavBar`, `CleanNavItem`, `_PulsePainter` | Navegación inferior y animación de selección. |
| `money_display.dart` | `MoneyDisplay`, `MoneyDisplaySize`, `MoneyLabel` | Presentación de importes con moneda y formato activo. |
| `premium_effects.dart` | `PremiumFadedEdges`, `GlassBoundary` | Efectos visuales reutilizables. |
| `status_badge.dart` | `StatusBadge`, `StatusDot` | Estados de préstamos, pagos y registros con foreground contrastado. |
| `widgets.dart` | Exportaciones públicas | Punto de entrada de widgets compartidos. |

### Widgets de presentación (`lib/presentation/widgets`)

| Archivo | Componentes declarados | Uso |
|---|---|---|
| `modals/currency_calculator_modal.dart` | `CurrencyCalculatorModal` y estado privado | Conversión monetaria contextual dentro de formularios de pago. |

### Infraestructura visual transversal

| Archivo | Responsabilidad |
|---|---|
| `lib/core/theme/app_colors.dart` | Fuente única de tokens de color, superficies, foreground y estados. |
| `lib/core/theme/app_theme.dart` | Temas claro/oscuro y conexión con `ColorScheme`. |
| `lib/core/theme/app_typography.dart` | Escala tipográfica compartida. |
| `lib/core/theme/app_text_styles.dart` | Estilos dependientes del tema. |
| `lib/core/theme/theme_provider.dart` | Persistencia y cambio de modo visual. |
| `lib/core/localization/locale_provider.dart` | Locales soportados, persistencia y cambio de idioma. |
| `lib/presentation/router.dart` | Rutas y construcción de pantallas. |
| `lib/presentation/shell_screen.dart` | Shell de navegación y superficie común. |

### Servicios con salida visible o documental

| Archivo | Superficie | Control aplicado |
|---|---|---|
| `lib/services/pdf_generator_service.dart` | PDF, recibos y reportes | Textos desde `S`; colores PDF aislados; encabezados localizados. |
| `lib/services/whatsapp_service.dart` | Mensajes compartidos | Plantillas desde l10n con parámetros. |
| `lib/services/payment_validation_service.dart` | Errores de validación de pago | Recibe `S` desde la capa de presentación. |
| `lib/services/payment_service.dart` | Resultado/errores de dominio | Usa códigos estables; la presentación debe traducirlos. |
| `lib/services/money_service.dart` | Formato numérico | Usa locale activo; fallback interno solo para símbolos de formato. |

### Regla para mantener el inventario

Un componente nuevo debe registrarse aquí con archivo, clase, superficie que afecta y prueba asociada. Si contiene texto visible, debe indicar la clave ARB utilizada; si contiene color, debe indicar el token o `ColorScheme` utilizado.
