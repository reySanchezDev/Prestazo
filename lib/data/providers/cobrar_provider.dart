import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/data/providers/database_providers.dart';

part 'cobrar_models.dart';
part 'cobrar_notifier_queries.dart';

/// Model for customer due data in "A Cobrar" screen
enum CobrarFilter {
  /// PrÃƒÂ©stamos prÃƒÂ³ximos a cobrar (segÃƒÂºn collectionPlanDays).
  upcoming,

  /// Todos los prÃƒÂ©stamos atrasados.
  overdue,
}

/// State for A Cobrar screen
class CobrarState {
  /// Crea un estado inicial para la pantalla "A Cobrar".
  const CobrarState({
    this.customers = const [],
    this.filteredCustomers = const [],
    this.isLoading = false,
    this.error,
    this.activeFilter = CobrarFilter.upcoming,
    this.searchQuery = '',
  });

  /// Lista completa de clientes con deudas segÃƒÂºn el filtro.
  final List<CustomerDueInfo> customers;

  /// Lista filtrada por la bÃƒÂºsqueda del usuario.
  final List<CustomerDueInfo> filteredCustomers;

  /// Indica si los datos se estÃƒÂ¡n cargando.
  final bool isLoading;

  /// Mensaje de error si la carga fallÃƒÂ³.
  final String? error;

  /// Filtro actualmente activo.
  final CobrarFilter activeFilter;

  /// Texto de bÃƒÂºsqueda actual.
  final String searchQuery;

  /// Crea una copia de este estado con los campos proporcionados actualizados.
  CobrarState copyWith({
    List<CustomerDueInfo>? customers,
    List<CustomerDueInfo>? filteredCustomers,
    bool? isLoading,
    String? error,
    CobrarFilter? activeFilter,
    String? searchQuery,
  }) {
    return CobrarState(
      customers: customers ?? this.customers,
      filteredCustomers: filteredCustomers ?? this.filteredCustomers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  /// Get customers in mora
  List<CustomerDueInfo> get customersInMora {
    return filteredCustomers.where((c) => c.isInMora).toList();
  }

  /// Get total pending interest
  double get totalPendingInterest {
    return filteredCustomers.fold(0, (sum, c) => sum + c.totalInterestPending);
  }
}

/// Notifier for A Cobrar screen data
class CobrarNotifier extends StateNotifier<CobrarState>
    with CobrarNotifierQueries {
  /// Crea un [CobrarNotifier] e inicia la carga de datos.
  CobrarNotifier(this._ref) : super(const CobrarState()) {
    loadData();
  }
  @override
  final Ref _ref;

  /// Load data based on current filter
  Future<void> loadData() async {
    state = state.copyWith(isLoading: true);
    try {
      final customers = await _fetchCustomersWithDueInfo(state.activeFilter);
      final filtered = _applySearch(customers, state.searchQuery);
      state = state.copyWith(
        customers: customers,
        filteredCustomers: filtered,
        isLoading: false,
      );
    } on Exception catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Apply search filter
  List<CustomerDueInfo> _applySearch(
    List<CustomerDueInfo> customers,
    String query,
  ) {
    if (query.isEmpty) return customers;
    final lowerQuery = query.toLowerCase();
    return customers.where((c) {
      final nameMatch = c.customerName.toLowerCase().contains(lowerQuery);
      final aliasMatch = c.alias?.toLowerCase().contains(lowerQuery) ?? false;
      final amountMatch =
          c.totalCapitalBalance.toString().contains(query) ||
          c.totalInterestPending.toString().contains(query);
      return nameMatch || aliasMatch || amountMatch;
    }).toList();
  }

  /// Set search query and filter
  void setSearch(String query) {
    final filtered = _applySearch(state.customers, query);
    state = state.copyWith(searchQuery: query, filteredCustomers: filtered);
  }

  /// Change filter and reload data
  Future<void> setFilter(CobrarFilter filter) async {
    state = state.copyWith(activeFilter: filter, searchQuery: '');
    await loadData();
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadData();
  }
}

/// Provider for A Cobrar screen
final cobrarProvider = StateNotifierProvider<CobrarNotifier, CobrarState>((
  ref,
) {
  // Watch refresh trigger to automatically reload data when database changes
  ref.watch(refreshTriggerProvider);
  return CobrarNotifier(ref);
});

/// Provider for customers in mora count
final customersInMoraCountProvider = Provider<int>((ref) {
  final state = ref.watch(cobrarProvider);
  return state.customersInMora.length;
});
