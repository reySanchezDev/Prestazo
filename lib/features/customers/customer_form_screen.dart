import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:uuid/uuid.dart';

part 'customer_form_view.dart';
part 'customer_form_actions.dart';

/// Pantalla de formulario de cliente para creaciÃƒÂ³n y ediciÃƒÂ³n con integraciÃƒÂ³n de Riverpod.
class CustomerFormScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [CustomerFormScreen].
  const CustomerFormScreen({super.key, this.customerId});

  /// Identificador opcional del cliente para el modo ediciÃƒÂ³n.
  final String? customerId;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _aliasController = TextEditingController();
  final _dniController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _coordsController = TextEditingController();
  final _notesController = TextEditingController();
  final _payDayController = TextEditingController();
  final _restrictionReasonController = TextEditingController();

  String _billingFrequency = 'MONTHLY';
  int? _preferredPayDay;
  bool _isRestricted = false;
  bool _isLoading = false;
  late Customer _existingCustomer;
  String? _selectedCategoryId;

  bool get isEditing => widget.customerId != null && widget.customerId != 'new';

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadCustomer();
    }
  }

  Future<void> _loadCustomer() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(customerRepositoryProvider);
      final customer = await repo.getCustomerById(widget.customerId!);
      if (customer != null && mounted) {
        _existingCustomer = customer;
        _nameController.text = customer.fullName;
        _aliasController.text = customer.alias ?? '';
        _dniController.text = customer.dni ?? '';
        _phoneController.text = customer.phone ?? '';
        _addressController.text = customer.address ?? '';
        _coordsController.text = customer.coords ?? '';
        _notesController.text = customer.notes ?? '';
        _isRestricted = customer.isRestricted;
        _restrictionReasonController.text = customer.restrictionReason ?? '';
        _billingFrequency = customer.billingFrequency;
        _preferredPayDay = customer.preferredPayDay;
        if (_preferredPayDay != null) {
          _payDayController.text = _preferredPayDay.toString();
        }
        _selectedCategoryId = customer.categoryId;
        setState(() {});
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText('${S.of(context).errorLoadCustomer}: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aliasController.dispose();
    _dniController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _coordsController.dispose();
    _notesController.dispose();
    _payDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildCustomerView(context);

  Widget _buildCategoryDropdown() {
    final categoriesAsync = ref.watch(customerCategoriesProvider);

    return categoriesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();

        return DropdownButtonFormField<String?>(
          initialValue: _selectedCategoryId,
          decoration: InputDecoration(
            labelText:
                '${S.of(context).customerCategory} (${S.of(context).optional})',
            prefixIcon: const Icon(Icons.category),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem<String?>(
              child: AppText(
                S.of(context).selectCategory,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ...categories.map(
              (cat) => DropdownMenuItem<String?>(
                value: cat.categoryId,
                child: AppText(cat.name),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() => _selectedCategoryId = value);
          },
        );
      },
    );
  }
}
