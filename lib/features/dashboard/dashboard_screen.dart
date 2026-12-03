import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/providers/currency_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/providers/providers.dart';

part 'dashboard_view.dart';
part 'dashboard_header.dart';
part 'dashboard_kpi.dart';
part 'dashboard_capital.dart';
part 'dashboard_summary.dart';
part 'dashboard_recent.dart';

/// Pantalla de Panel de Control (Dashboard) - Pantalla principal con KPIs reales de la base de datos.
class DashboardScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [DashboardScreen].
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Check for scheduled backups after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduledBackups();
    });
  }

  Future<void> _checkScheduledBackups() async {
    try {
      final settings = await ref.read(appSettingsProvider.future);
      final backupService = ref.read(backupServiceProvider);

      await backupService.checkScheduledBackup(
        frequency: settings.backupFrequency,
        retentionDays: settings.backupRetentionDays,
        retries: 3,
        customName: settings.backupCustomName,
      );
    } on Exception catch (_) {
      // Ignore error checking backup
    }
  }

  @override
  Widget build(BuildContext context) => _buildDashboardView(context);
}
