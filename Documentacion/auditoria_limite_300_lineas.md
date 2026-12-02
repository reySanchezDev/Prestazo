# Auditoría de límite de 300 líneas

**Fecha:** 2026-11-30  
**Regla:** ningún archivo de código mantenible debe superar 300 líneas.  
**Método:** conteo físico de líneas con PowerShell sobre `lib/`, `test/` y código Android.

## Resultado

Se encontraron **41 archivos mantenibles dentro de `lib/`** por encima de 300 líneas. Esto es un incumplimiento real de la regla y queda registrado como deuda de refactorización; no se fragmentaron automáticamente porque hacerlo sin revisar responsabilidades puede cambiar comportamiento.

Los catálogos generados de localización (`lib/l10n/*.dart`) se excluyen de la regla de código mantenible: son artefactos generados por Flutter desde ARB. También se excluyen los mocks generados de pruebas.

## Archivos de aplicación que incumplen

| Líneas | Archivo | Área | Prioridad de división |
|---:|---|---|---|
| 2443 | `lib/presentation/screens/settings/settings_screen.dart` | configuración, respaldo y mantenimiento | P0 |
| 2343 | `lib/data/database/database_helper.dart` | esquema, migraciones y operaciones DB | P0 |
| 2248 | `lib/presentation/screens/payments/payment_form_screen.dart` | formulario, cálculo y pago | P0 |
| 1567 | `lib/services/pdf_generator_service.dart` | documentos PDF | P1 |
| 1443 | `lib/presentation/screens/loans/loan_form_screen.dart` | formulario y reglas de préstamo | P0 |
| 1197 | `lib/presentation/screens/loans/loan_detail_screen.dart` | detalle, ciclos y acciones | P1 |
| 876 | `lib/data/repositories/payment_repository.dart` | persistencia de pagos | P1 |
| 830 | `lib/presentation/screens/dashboard/dashboard_screen.dart` | dashboard y tarjetas | P1 |
| 813 | `lib/presentation/screens/reports/reports_screen.dart` | reportes y filtros | P1 |
| 717 | `lib/presentation/screens/reports/fx_differential_report_screen.dart` | reporte FX | P1 |
| 643 | `lib/presentation/screens/settings/monetary_settings_screen.dart` | configuración monetaria | P1 |
| 635 | `lib/presentation/screens/loans/loan_edit_screen.dart` | edición y recálculo | P1 |
| 635 | `lib/services/billing_cycle_service.dart` | ciclos de cobro | P1 |
| 630 | `lib/presentation/screens/customers/customer_detail_screen.dart` | detalle y préstamos | P1 |
| 614 | `lib/presentation/screens/customers/customer_form_screen.dart` | formulario y validación | P1 |
| 576 | `lib/presentation/screens/settings/plan_form_screen.dart` | formulario de plan | P1 |
| 566 | `lib/data/models/app_settings.dart` | modelo de configuración | P2 |
| 521 | `lib/data/providers/cobrar_provider.dart` | estado de cobros | P1 |
| 510 | `lib/presentation/screens/settings/financial_policy_screen.dart` | política financiera | P1 |
| 500 | `lib/presentation/screens/cobrar/cobrar_screen.dart` | lista de cobros | P1 |
| 492 | `lib/presentation/screens/settings/company_settings_screen.dart` | datos de empresa | P1 |
| 490 | `lib/presentation/screens/customers/customers_screen.dart` | lista y filtros | P1 |
| 487 | `lib/services/backup_service.dart` | respaldos | P1 |
| 457 | `lib/data/repositories/loan_repository.dart` | persistencia de préstamos | P1 |
| 447 | `lib/services/interest_calculation_service.dart` | cálculo financiero | P1 |
| 392 | `lib/services/currency_service.dart` | monedas y tipos de cambio | P2 |
| 369 | `lib/core/widgets/arc_sidebar.dart` | navegación | P2 |
| 367 | `lib/presentation/screens/reports/currency_differential_report_screen.dart` | reporte monetario | P1 |
| 363 | `lib/services/payment_service.dart` | reglas de pago | P1 |
| 358 | `lib/data/models/loan.dart` | modelo de préstamo | P2 |
| 355 | `lib/presentation/screens/settings/payment_frequencies_screen.dart` | CRUD de frecuencias | P1 |
| 347 | `lib/presentation/screens/settings/customer_categories_screen.dart` | CRUD de categorías | P1 |
| 347 | `lib/presentation/screens/settings/exchange_rate_form_screen.dart` | formulario de tasas | P1 |
| 335 | `lib/data/providers/dashboard_provider.dart` | estado del dashboard | P2 |
| 330 | `lib/data/models/payment.dart` | modelo de pago | P2 |
| 328 | `lib/data/repositories/billing_cycle_repository.dart` | persistencia de ciclos | P2 |
| 321 | `lib/presentation/screens/settings/scheduled_backup_screen.dart` | respaldo programado | P1 |
| 312 | `lib/core/theme/app_theme.dart` | temas claro/oscuro | P1 |
| 303 | `lib/core/widgets/clean_premium_nav_bar.dart` | navegación | P2 |
| 302 | `lib/data/repositories/cobrar_repository.dart` | persistencia de cobros | P2 |
| 301 | `lib/presentation/widgets/modals/currency_calculator_modal.dart` | calculadora monetaria | P2 |

## Archivos fuera de `lib/`

El conteo general también detectó pruebas grandes (`test/reproduction_bug_test.mocks.dart`, `test/logic_repro_test.dart` y `test/financial_convention_test.dart`). El mock es generado; las dos pruebas deben dividirse cuando se aborde la deuda de pruebas.

## Plan de refactorización seguro

1. P0: separar `settings_screen`, `database_helper`, `payment_form_screen` y `loan_form_screen` por responsabilidad, sin cambiar rutas ni contratos públicos.
2. P1: extraer subcomponentes de UI, coordinadores de flujo y servicios de dominio; conservar pruebas antes de cada extracción.
3. P2: dividir modelos/repositorios cercanos al límite y utilidades de navegación/tema.
4. Agregar una guardia automatizada que falle si un archivo mantenible supera 300 líneas, excluyendo únicamente archivos generados declarados.
5. Ejecutar `flutter analyze` y la suite de pruebas después de cada grupo, antes de continuar con el siguiente.

Esta auditoría queda documentada; la regla de 300 líneas aún **no está cerrada** hasta completar la refactorización.
