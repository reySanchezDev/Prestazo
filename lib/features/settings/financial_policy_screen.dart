import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/business_financial_policy.dart';
import 'package:prestamos_app/data/providers/database_providers.dart';

part 'financial_policy_preview.dart';
part 'financial_policy_view.dart';

/// Screen for configuring Business Financial Policy (Day Count Convention)
/// Location: Ajustes ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ PolÃƒÆ’Ã‚Â­ticas del Negocio ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ ConvenciÃƒÆ’Ã‚Â³n Financiera
/// Pantalla para configurar la polÃƒÆ’Ã‚Â­tica financiera del negocio (convenciÃƒÆ’Ã‚Â³n de conteo de dÃƒÆ’Ã‚Â­as).
class FinancialPolicyScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [FinancialPolicyScreen].
  const FinancialPolicyScreen({super.key});

  @override
  ConsumerState<FinancialPolicyScreen> createState() =>
      _FinancialPolicyScreenState();
}

class _FinancialPolicyScreenState extends ConsumerState<FinancialPolicyScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();

  // Form fields
  String _dayCountConvention = '30/360';
  int _daysPerMonth = 30;
  int _daysPerYear = 360;
  String _prorationRule = 'CYCLE_PROPORTION';
  int _roundingDecimals = 2;
  String _roundingMode = 'HALF_UP';

  bool _isLoading = true;
  bool _isSaving = false;

  // Preview calculation values
  final double _previewPrincipal = 10000;
  final double _previewRate = 10; // 10% monthly
  final int _previewDays = 15;

  @override
  void initState() {
    super.initState();
    _loadCurrentPolicy();
  }

  Future<void> _loadCurrentPolicy() async {
    try {
      final repo = ref.read(businessPolicyRepositoryProvider);
      final policy = await repo.getActivePolicy();
      setState(() {
        _dayCountConvention = policy.dayCountConvention;
        _daysPerMonth = policy.daysPerMonth;
        _daysPerYear = policy.daysPerYear;
        _prorationRule = policy.prorationRule;
        _roundingDecimals = policy.roundingDecimals;
        _roundingMode = policy.roundingMode;
        _isLoading = false;
      });
    } on Exception catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              '${S.of(context).errorLoadingFinancialPolicy}: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> _savePolicy() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(businessPolicyRepositoryProvider);
      final now = DateTime.now();

      final newPolicy = BusinessFinancialPolicy(
        id: 'policy_${now.millisecondsSinceEpoch}',
        dayCountConvention: _dayCountConvention,
        daysPerMonth: _daysPerMonth,
        daysPerYear: _daysPerYear,
        prorationRule: _prorationRule,
        roundingDecimals: _roundingDecimals,
        roundingMode: _roundingMode,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await repo.saveAsActivePolicy(newPolicy);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).financialPolicySaved),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText('${S.of(context).errorSavingFinancialPolicy}: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  /// Calculate preview interest based on current settings
  double get _previewInterest {
    final dailyRate = _previewRate / _daysPerMonth;
    return _previewPrincipal * (dailyRate / 100) * _previewDays;
  }

  @override
  Widget build(BuildContext context) => _buildPolicyView(context);
}
