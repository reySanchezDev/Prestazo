import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/data/models/currency_context.dart';

/// Dashboard statistics state
class DashboardStats {
  /// Crea una instancia de [DashboardStats] con las estadísticas del tablero.
  const DashboardStats({
    this.activeCustomers = 0,
    this.activeLoans = 0,
    this.totalPrincipalBalance = 0,
    this.totalOriginalPrincipal = 0,
    this.collectedToday = 0,
    this.capitalRecoveredToday = 0,
    this.overdueCount = 0,
    this.paymentsTodayCount = 0,
    this.availableCapital = 0,
    this.earningsMonth = 0,
    this.projectedEarnings = 0,
    this.isLoading = false,
    this.error,
    this.currencyContext,
    this.displaySymbol = CurrencyUtils.defaultDisplaySymbol,
    this.showRateWarning = false,
  });

  /// Cantidad de clientes activos.
  final int activeCustomers;

  /// Cantidad de préstamos activos.
  final int activeLoans;

  /// Saldo capital total pendiente (en moneda de visualización).
  final double totalPrincipalBalance;

  /// Capital original total prestado (en moneda de visualización).
  final double totalOriginalPrincipal;

  /// Monto total recaudado hoy.
  final double collectedToday;

  /// Capital recuperado hoy.
  final double capitalRecoveredToday;

  /// Cantidad de préstamos vencidos.
  final int overdueCount;

  /// Cantidad de pagos recibidos hoy.
  final int paymentsTodayCount;

  /// Capital total disponible para prestar (en moneda de visualización).
  final double availableCapital;

  /// Ganancias realizadas en el mes actual.
  final double earningsMonth;

  /// Ganancias proyectadas para el mes.
  final double projectedEarnings;

  /// Indica si los datos se están cargando.
  final bool isLoading;

  /// Mensaje de error, si existe.
  final String? error;

  /// Contexto de divisas (base, visualización, tasa).
  final CurrencyContext? currencyContext;

  /// Símbolo de moneda a mostrar.
  final String displaySymbol;

  /// Indica si hay una advertencia de tasa de cambio (ej: tasa antigua o manual).
  final bool showRateWarning;

  /// Crea una copia de las estadísticas con los campos proporcionados actualizados.
  DashboardStats copyWith({
    int? activeCustomers,
    int? activeLoans,
    double? totalPrincipalBalance,
    double? totalOriginalPrincipal,
    double? collectedToday,
    double? capitalRecoveredToday,
    int? overdueCount,
    int? paymentsTodayCount,
    double? availableCapital,
    double? earningsMonth,
    double? projectedEarnings,
    bool? isLoading,
    String? error,
    CurrencyContext? currencyContext,
    String? displaySymbol,
    bool? showRateWarning,
  }) {
    return DashboardStats(
      activeCustomers: activeCustomers ?? this.activeCustomers,
      activeLoans: activeLoans ?? this.activeLoans,
      totalPrincipalBalance:
          totalPrincipalBalance ?? this.totalPrincipalBalance,
      totalOriginalPrincipal:
          totalOriginalPrincipal ?? this.totalOriginalPrincipal,
      collectedToday: collectedToday ?? this.collectedToday,
      capitalRecoveredToday:
          capitalRecoveredToday ?? this.capitalRecoveredToday,
      overdueCount: overdueCount ?? this.overdueCount,
      paymentsTodayCount: paymentsTodayCount ?? this.paymentsTodayCount,
      availableCapital: availableCapital ?? this.availableCapital,
      earningsMonth: earningsMonth ?? this.earningsMonth,
      projectedEarnings: projectedEarnings ?? this.projectedEarnings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currencyContext: currencyContext ?? this.currencyContext,
      displaySymbol: displaySymbol ?? this.displaySymbol,
      showRateWarning: showRateWarning ?? this.showRateWarning,
    );
  }

  /// Get percentage of capital recovered overall
  double get capitalRecoveryPercentage {
    if (totalOriginalPrincipal == 0) return 0;
    final recovered = totalOriginalPrincipal - totalPrincipalBalance;
    return (recovered / totalOriginalPrincipal) * 100;
  }

  /// Get capital recovered amount overall
  double get capitalRecovered {
    return totalOriginalPrincipal - totalPrincipalBalance;
  }

  /// Get percentage of available capital used
  double get capitalUsagePercentage {
    if (availableCapital <= 0) return 0;
    return (totalPrincipalBalance / availableCapital) * 100;
  }

  /// Get remaining capital to lend
  double get remainingCapital {
    if (availableCapital <= 0) return 0;
    return (availableCapital - totalPrincipalBalance).clamp(0, double.infinity);
  }
}
