import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/providers/cobrar_provider.dart';

part 'cobrar_customer_due_card.dart';

/// Pantalla "A Cobrar" - Pantalla operacional principal para prÃƒÂ©stamos prÃƒÂ³ximos a cobrar.
class CobrarScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [CobrarScreen].
  const CobrarScreen({super.key});

  @override
  ConsumerState<CobrarScreen> createState() => _CobrarScreenState();
}

class _CobrarScreenState extends ConsumerState<CobrarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    // Map tab index to filter
    final filters = [CobrarFilter.upcoming, CobrarFilter.overdue];
    if (_tabController.index < filters.length) {
      ref
          .read(cobrarProvider.notifier)
          .setFilter(filters[_tabController.index]);
    }
    _searchController.clear();
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cobrarState = ref.watch(cobrarProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Localized tabs
    final tabLabels = [S.of(context).tabUpcoming, S.of(context).tabOverdue];

    return Scaffold(
      appBar: AppBar(
        title: AppText(S.of(context).collectionTitle),
        bottom: TabBar(
          controller: _tabController,
          labelColor: colorScheme.onPrimary,
          unselectedLabelColor: colorScheme.onPrimary.withValues(alpha: 0.7),
          indicatorColor: colorScheme.onPrimary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: tabLabels.map((l) => Tab(text: l)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: colorScheme.surface,
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: S.of(context).searchCollectionHint,
                hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                suffixIcon: cobrarState.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(cobrarProvider.notifier).setSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.primary, width: 2),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                ref.read(cobrarProvider.notifier).setSearch(value);
              },
            ),
          ),
          // Content
          Expanded(child: _buildBody(cobrarState)),
        ],
      ),
    );
  }

  Widget _buildBody(CobrarState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return AppError(
        title: S.of(context).error,
        message: S.of(context).genericError(state.error!),
        onRetry: () => ref.read(cobrarProvider.notifier).refresh(),
      );
    }

    if (state.filteredCustomers.isEmpty) {
      if (state.searchQuery.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              AppText(
                S.of(context).noResults,
                style: AppTypography.titleMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              AppText(
                '${S.of(context).noResultsFor} "${state.searchQuery}"',
                style: AppTypography.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(cobrarProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.filteredCustomers.length,
        itemBuilder: (context, index) {
          final customer = state.filteredCustomers[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CustomerDueCard(
              customer: customer,
              filter: state.activeFilter,
              onTap: () => context.push('/customer/${customer.customerId}'),
              onPayment: () => context.push(
                '/payment/new',
                extra: {'customerId': customer.customerId},
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final filter = ref.watch(cobrarProvider).activeFilter;
    String title;
    String? message;

    switch (filter) {
      case CobrarFilter.upcoming:
        title = S.of(context).noCollectionUpcomingTitle;
        message = S.of(context).noCollectionUpcomingMsg;
      case CobrarFilter.overdue:
        title = S.of(context).noCollectionOverdueTitle;
        message = S.of(context).noCollectionOverdueMsg;
    }

    return AppEmptyState(
      icon: filter == CobrarFilter.overdue
          ? Icons.check_circle
          : Icons.receipt_long,
      title: title,
      message: message,
      actionLabel: S.of(context).newCustomer,
      onAction: () => context.push('/customer/new'),
    );
  }
}
