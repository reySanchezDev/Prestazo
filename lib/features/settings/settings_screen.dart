// ignore_for_file: deprecated_member_use // Using some older platform pickers for legacy support
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/theme/theme_provider.dart';
import 'package:prestamos_app/core/widgets/app_info_dialog.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/app_settings.dart';
import 'package:prestamos_app/data/providers/cobrar_provider.dart';
import 'package:prestamos_app/data/providers/database_providers.dart';
import 'package:prestamos_app/features/settings/financial_policy_screen.dart';
import 'package:prestamos_app/services/services.dart';

part 'settings_company.dart';
part 'settings_monetary.dart';
part 'settings_validations.dart';
part 'settings_catalog.dart';
part 'settings_policies.dart';
part 'settings_policy_general.dart';
part 'settings_policy_tolerance.dart';
part 'settings_policy_collection_order.dart';
part 'settings_sequences.dart';
part 'settings_loan_number.dart';
part 'settings_receipt_number.dart';
part 'settings_report.dart';
part 'settings_maintenance.dart';
part 'settings_deletion_options.dart';
part 'settings_deletion_execute.dart';
part 'settings_error_dialog.dart';
part 'settings_appearance.dart';
part 'settings_language.dart';
part 'settings_about.dart';
part 'settings_payment_order.dart';
part 'settings_backups_view.dart';
part 'settings_backup_date.dart';
part 'settings_backup_restore_picker.dart';
part 'settings_backup_restore.dart';
part 'settings_recalculate.dart';
part 'settings_backup_folder.dart';
part 'settings_export.dart';
part 'settings_backup_execute.dart';
part 'settings_file_exists.dart';

/// Pantalla de ajustes para la configuraciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n de la aplicaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n.
class SettingsScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _loanNumberController = TextEditingController();
  final _receiptNumberController = TextEditingController();
  final _disbursementLegendController = TextEditingController();
  final _paymentLegendController = TextEditingController();

  // State variables
  bool _capitalizeInterest = false;
  int _moratoriumDays = 0;
  String _paymentOrder = 'INTEREST_FIRST';
  bool _validateDni = false;
  bool _shareReceiptsWhatsApp = false;
  bool _enableCapitalRestriction = true;
  int _capitalRestrictionDays = 10;
  bool _isLoaded = false;
  bool _dailyAccrualEnabled = false;
  bool _allowMultipleLoans = false;
  int _collectionPlanDays = 3;

  // Report settings state
  bool _showDisbursementSignatures = true;
  bool _showPaymentSignatures = true;
  bool _showDisbursementLegend = false;
  bool _showPaymentLegend = false;

  @override
  void dispose() {
    _loanNumberController.dispose();
    _receiptNumberController.dispose();
    _disbursementLegendController.dispose();
    _paymentLegendController.dispose();
    super.dispose();
  }

  void _loadSettings(AppSettings settings) {
    // Always update internal state to match settings
    if (_capitalizeInterest != settings.capitalizeUnpaidInterest) {
      _capitalizeInterest = settings.capitalizeUnpaidInterest;
    }
    _moratoriumDays = settings.moratoriumDays;
    _paymentOrder = settings.paymentApplyOrder;
    _dailyAccrualEnabled = settings.dailyAccrualEnabled;
    _allowMultipleLoans = settings.allowMultipleLoans;
    _validateDni = settings.validateDni;
    _shareReceiptsWhatsApp = settings.shareReceiptsWhatsApp;
    _enableCapitalRestriction = settings.enableCapitalRestriction;
    _capitalRestrictionDays = settings.capitalRestrictionDays;
    _collectionPlanDays = settings.collectionPlanDays;

    _showDisbursementSignatures = settings.showDisbursementSignatures;
    _showPaymentSignatures = settings.showPaymentSignatures;
    _showDisbursementLegend = settings.showDisbursementLegend;
    _showPaymentLegend = settings.showPaymentLegend;

    // Only update text controllers if they are empty (first load)
    // or if we want to force sync (like loan number which changes externally)
    if (!_isLoaded) {
      _disbursementLegendController.text = settings.disbursementLegend ?? '';
      _paymentLegendController.text = settings.paymentLegend ?? '';
      _isLoaded = true;
    }

    // Always sync loan number (Display Last Used = Next - 1)
    final correctLoanNum = _decrementStringCode(settings.loanNextNumber);
    if (_loanNumberController.text != correctLoanNum) {
      _loanNumberController.text = correctLoanNum;
    }

    // Always sync receipt number
    final correctReceiptNum = _decrementStringCode(settings.receiptNextNumber);
    if (_receiptNumberController.text != correctReceiptNum) {
      _receiptNumberController.text = correctReceiptNum;
    }
  }

  /// Helper to decrement alphanumeric codes (Display Logic)
  /// Reverses the increment logic to show the "Last Used" code
  String _decrementStringCode(String code) {
    if (code == '1') return '0';
    if (code.isEmpty) return '';

    final regex = RegExp(r'(\d+)$');
    final match = regex.firstMatch(code);

    if (match != null) {
      final numberStr = match.group(1)!;
      final prefix = code.substring(0, code.length - numberStr.length);
      final number = int.parse(numberStr);

      if (number > 0) {
        final newNumber = number - 1;
        // Preserve padding
        var newNumberStr = newNumber.toString();
        if (newNumberStr.length < numberStr.length) {
          newNumberStr = newNumberStr.padLeft(numberStr.length, '0');
        }
        return '$prefix$newNumberStr';
      }
    }
    return code; // Fallback if cannot decrement
  }

  /// Helper to increment alphanumeric codes (Save Logic)
  String _incrementStringCode(String code) {
    if (code.isEmpty) return '1';

    final regex = RegExp(r'(\d+)$');
    final match = regex.firstMatch(code);

    if (match != null) {
      final numberStr = match.group(1)!;
      final prefix = code.substring(0, code.length - numberStr.length);
      final number = int.parse(numberStr);
      final newNumber = number + 1;

      var newNumberStr = newNumber.toString();
      if (newNumberStr.length < numberStr.length) {
        newNumberStr = newNumberStr.padLeft(numberStr.length, '0');
      }
      return '$prefix$newNumberStr';
    } else {
      return '${code}1';
    }
  }

  // ... (Keeping _saveSetting unchanged) ...
  Future<void> _saveSetting(String key, dynamic value) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.updateSetting(key, value);
    ref
      ..invalidate(appSettingsProvider)
      ..invalidate(cobrarProvider);
    // Force global refresh to update Dashboard and other screens dependent on settings
    ref.read(refreshTriggerProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).settings)),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: AppText(S.of(context).genericError(e.toString()))),
        data: (settings) {
          _loadSettings(settings);
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(appSettingsProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppText(
                  S.of(context).business,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildCompanyCard(),
                const SizedBox(height: 24),
                AppText(S.of(context).catalog, style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                _buildCatalogCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).monetaryManagement,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildMonetaryCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).businessPolicies,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildPoliciesCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).sequences,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildSequencesCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).reportSettings,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildReportSettingsCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).validations,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildValidationsCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).maintenance,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildMaintenanceCard(),
                const SizedBox(height: 24),
                AppText(
                  S.of(context).appearance,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildAppearanceCard(),
                const SizedBox(height: 24),
                AppText(S.of(context).about, style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                _buildAboutCard(),
              ],
            ),
          );
        },
      ),
    );
  }
}
