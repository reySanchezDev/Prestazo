import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/providers/currency_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/features/reports/fx_differential_report_screen.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

part 'reports_view.dart';
part 'reports_realized.dart';
part 'reports_projected.dart';
part 'reports_actions.dart';

/// Pantalla principal de reportes.
class ReportsScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [ReportsScreen].
  const ReportsScreen({super.key, this.initialTab = 0});

  /// PestaÃƒÂ±a inicial a mostrar.
  final int initialTab;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedTab = 0; // 0 = Ganancias Reales, 1 = ProyecciÃƒÂ³n
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  // Realized Earnings Data
  double _realizedTotal = 0;
  List<Map<String, dynamic>> _paymentsDetail = [];
  bool _isLoadingRealized = false;

  // Projected Data
  double _projectedTotal = 0;
  List<Loan> _activeLoans = [];
  bool _isLoadingProjected = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _startDate = DateTime(DateTime.now().year, DateTime.now().month);
    _endDate = DateTime.now();
    _loadRealizedEarnings();
    _loadProjectedEarnings();
  }

  Future<void> _loadRealizedEarnings() async {
    setState(() => _isLoadingRealized = true);
    final paymentRepo = ref.read(paymentRepositoryProvider);
    final currencyService = ref.read(currencyServiceProvider).value;

    try {
      // Use start of next day for exclusive end date comparison
      // This properly handles all timezone scenarios
      final exclusiveEndDate = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
      ).add(const Duration(days: 1));

      final earningsByCurrency = await paymentRepo
          .getRealizedEarningsByCurrency(
            startDate: _startDate,
            endDate: exclusiveEndDate,
          );

      // Use proper multi-currency aggregation via CurrencyService
      double total = 0;
      if (currencyService != null) {
        final context = await currencyService.getContext();
        total = await currencyService.aggregateMultiCurrencyToDisplay(
          earningsByCurrency,
          context,
        );
      } else {
        // Fallback: sum literal (should not happen in production)
        earningsByCurrency.forEach((_, amount) => total += amount);
      }

      final details = await paymentRepo.getPaymentsWithDetails(
        fromDate: _startDate,
        toDate: exclusiveEndDate,
      );

      if (mounted) {
        setState(() {
          _realizedTotal = total;
          _paymentsDetail = details;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingRealized = false);
    }
  }

  Future<void> _loadProjectedEarnings() async {
    setState(() => _isLoadingProjected = true);
    final repo = ref.read(loanRepositoryProvider);
    final currencyService = ref.read(currencyServiceProvider).value;

    try {
      final projectedByCurrency = await repo
          .getProjectedMonthlyEarningsByCurrency();
      final loans = await repo.getActiveLoans();

      // Use proper multi-currency aggregation via CurrencyService
      double total = 0;
      if (currencyService != null) {
        final context = await currencyService.getContext();
        total = await currencyService.aggregateMultiCurrencyToDisplay(
          projectedByCurrency,
          context,
        );
      } else {
        // Fallback: sum literal (should not happen in production)
        projectedByCurrency.forEach((_, amount) => total += amount);
      }

      if (mounted) {
        setState(() {
          _projectedTotal = total;
          _activeLoans = loans;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingProjected = false);
    }
  }

  // GlobalKey for ArcSideBar control
  final GlobalKey<ArcSideBarState> _arcSideBarKey =
      GlobalKey<ArcSideBarState>();

  @override
  Widget build(BuildContext context) => _buildReportsView(context);
}
