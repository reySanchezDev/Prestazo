import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_text_styles.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/providers/providers.dart';

part 'customer_detail_sections.dart';
part 'customer_detail_actions.dart';
part 'customer_detail_widgets.dart';

/// Pantalla de detalle del cliente - Vista consolidada de la cuenta con datos reales.
class CustomerDetailScreen extends ConsumerWidget {
  /// Crea una instancia de [CustomerDetailScreen].
  const CustomerDetailScreen({required this.customerId, super.key});

  /// Identificador ÃƒÂºnico del cliente.
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerByIdProvider(customerId));
    final loansAsync = ref.watch(loansByCustomerProvider(customerId));

    return customerAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: AppText(S.of(context).customer)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: AppText(S.of(context).customer)),
        body: AppError(
          title: S.of(context).error,
          message: S.of(context).genericError(error.toString()),
          onRetry: () => ref.invalidate(customerByIdProvider(customerId)),
        ),
      ),
      data: (customer) {
        if (customer == null) {
          return Scaffold(
            appBar: AppBar(title: AppText(S.of(context).customer)),
            body: AppEmptyState(
              icon: Icons.person_off,
              title: S.of(context).customerNotFound,
            ),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Custom app bar with customer info
              _buildSliverAppBar(context, customer, ref),

              // Account summary
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildAccountSummary(context, loansAsync, customer),
                ),
              ),

              // Quick actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildQuickActions(context),
                ),
              ),

              // Loans section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildLoansSection(context, ref, loansAsync),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
