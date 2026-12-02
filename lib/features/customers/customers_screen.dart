import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/widgets/premium_effects.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

part 'customers_screen_items.dart';

/// Pantalla de lista de clientes con integraciÃ³n de Riverpod.
class CustomersScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [CustomersScreen].
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterType = 'all'; // all, active, inactive, biweekly, monthly

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersState = ref.watch(customersProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: AppText(
          S.of(context).navCustomers,
          variant: TextVariant.headlineMedium,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background List with Faded Edges
          Positioned.fill(
            child: PremiumFadedEdges(
              fadeBottom: false,
              child: _buildCustomersList(customersState),
            ),
          ),

          // Header with Glassmorphism
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassBoundary(
              opacity: 0.12,
              blur: 12,
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  width: 0.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: AppSearchField(
                      controller: _searchController,
                      hint: S.of(context).searchHint,
                      onChanged: (value) {
                        ref
                            .read(customersProvider.notifier)
                            .setSearchQuery(value);
                      },
                      onClear: () {
                        ref.read(customersProvider.notifier).setSearchQuery('');
                      },
                    ),
                  ),

                  // Customer count
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        AppText(
                          '${_getFilteredCustomers(customersState).length} ${S.of(context).customers}',
                          variant: TextVariant.bodySmall,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const Spacer(),
                        if (_filterType != 'all')
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _filterType = 'all'),
                            icon: const Icon(Icons.clear, size: 16),
                            label: AppText(
                              S.of(context).clearFilter,
                              variant: TextVariant.labelSmall,
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/customer/new'),
        elevation: 8,
        highlightElevation: 12,
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.person_add, size: 28),
      ),
    );
  }

  List<Customer> _getFilteredCustomers(CustomersState state) {
    var customers = state.filteredCustomers;

    switch (_filterType) {
      case 'active':
        customers = customers.where((c) => c.status == 'ACTIVE').toList();
      case 'inactive':
        customers = customers.where((c) => c.status == 'INACTIVE').toList();
      case 'biweekly':
        customers = customers
            .where((c) => c.billingFrequency == 'BIWEEKLY')
            .toList();
      case 'monthly':
        customers = customers
            .where((c) => c.billingFrequency == 'MONTHLY')
            .toList();
    }

    return customers;
  }

  Widget _buildCustomersList(CustomersState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return AppError(
        title: S.of(context).error,
        message: S
            .of(context)
            .genericError(_localizedCustomerError(state.error!)),
        onRetry: () => ref.read(customersProvider.notifier).loadCustomers(),
      );
    }

    final customers = _getFilteredCustomers(state);

    if (customers.isEmpty) {
      return AppEmptyState(
        icon: Icons.people_outline,
        title: state.searchQuery.isEmpty
            ? S.of(context).noCustomers
            : S.of(context).noResults,
        message: state.searchQuery.isEmpty
            ? S.of(context).addFirstCustomer
            : S.of(context).tryAnotherTerm,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(customersProvider.notifier).loadCustomers(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 110, 16, 16),
        itemCount: customers.length,
        itemBuilder: (context, index) {
          final customer = customers[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CustomerListItem(
              customer: customer,
              onTap: () => context.push('/customer/${customer.customerId}'),
            ),
          );
        },
      ),
    );
  }

  String _localizedCustomerError(String error) {
    if (error == CustomerErrorCodes.hasActiveLoans) {
      return S.of(context).cannotDeactivateCustomerWithLoans;
    }
    return error;
  }

  void _showFilterDialog() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).filterCustomers,
                    variant: TextVariant.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  _buildFilterOption(S.of(context).all, 'all', setModalState),
                  _buildFilterOption(
                    S.of(context).statusActive,
                    'active',
                    setModalState,
                  ),
                  _buildFilterOption(
                    S.of(context).statusInactive,
                    'inactive',
                    setModalState,
                  ),
                  _buildFilterOption(
                    S.of(context).biweekly,
                    'biweekly',
                    setModalState,
                  ),
                  _buildFilterOption(
                    S.of(context).monthly,
                    'monthly',
                    setModalState,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption(
    String label,
    String value,
    StateSetter setModalState,
  ) {
    final isSelected = _filterType == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: AppText(label),
      onTap: () {
        setModalState(() {});
        setState(() => _filterType = value);
        Navigator.pop(context);
      },
    );
  }
}
