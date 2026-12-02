part of 'customer_form_screen.dart';

// This extension is the same State implementation split across a library part.

/// Submit and validation actions extracted from the state class.
extension _CustomerFormActions on _CustomerFormScreenState {
  void _showManualValidationError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText(message), backgroundColor: AppColors.danger),
    );
  }

  Future<void> _submitForm() async {
    // 1. Force validation of UI fields
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      return;
    }

    // 2. EXTRA SAFETY: Manual Validation of DNI logic
    final settings = ref.read(appSettingsProvider).value;
    if ((settings?.validateDniFormat ?? false) && settings?.dniMask != null) {
      final mask = settings!.dniMask!;
      final dni = _dniController.text.trim();

      // Perform same logic as UI validator
      if (dni.isNotEmpty && dni.length != mask.length) {
        _showManualValidationError(S.of(context).dniLength(mask.length));
        return;
      }

      for (var i = 0; i < mask.length; i++) {
        final maskChar = mask[i];
        final inputChar = dni[i];
        var error = false;
        if (maskChar == '#') {
          if (!RegExp(r'\d').hasMatch(inputChar)) error = true;
        } else if (maskChar == '@') {
          if (!RegExp('[a-zA-Z]').hasMatch(inputChar)) error = true;
        } else if (maskChar == '*') {
          // ok
        } else {
          if (inputChar != maskChar) error = true;
        }

        if (error) {
          _showManualValidationError(S.of(context).invalidDniFormat);
          return;
        }
      }
    }

    _updateState(() => _isLoading = true);

    try {
      // Check for duplicate DNI if validation is enabled
      final settings = ref.read(appSettingsProvider).value;
      final dni = _dniController.text.trim();

      if ((settings?.validateDni ?? false) && dni.isNotEmpty) {
        final repo = ref.read(customerRepositoryProvider);
        final existingCustomer = await repo.getCustomerByDni(
          dni,
          excludeId: isEditing ? widget.customerId : null,
        );

        if (existingCustomer != null) {
          if (mounted) {
            _updateState(() => _isLoading = false);
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Expanded(child: AppText(S.of(context).dniDuplicate)),
                  ],
                ),
                content: AppText(
                  S
                      .of(context)
                      .duplicateDniDetails(
                        dni,
                        existingCustomer.displayName,
                        existingCustomer.phone ?? S.of(context).notAvailable,
                      ),
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: AppText(S.of(context).understood),
                  ),
                ],
              ),
            );
          }
          return;
        }
      }

      final now = DateTime.now();
      final customer = isEditing
          ? _existingCustomer.copyWith(
              fullName: _nameController.text.trim(),
              alias: _aliasController.text.trim().isEmpty
                  ? null
                  : _aliasController.text.trim(),
              phone: _phoneController.text.trim(),
              address: _addressController.text.trim(),
              dni: _dniController.text.trim(),
              coords: _coordsController.text.trim(),
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
              billingFrequency: _billingFrequency,
              preferredPayDay: _preferredPayDay,
              isRestricted: _isRestricted,
              restrictionReason:
                  _restrictionReasonController.text.trim().isEmpty
                  ? null
                  : _restrictionReasonController.text.trim(),
              categoryId: _selectedCategoryId,
              updatedAt: now,
            )
          : Customer(
              customerId: const Uuid().v4(),
              fullName: _nameController.text.trim(),
              alias: _aliasController.text.trim().isEmpty
                  ? null
                  : _aliasController.text.trim(),
              phone: _phoneController.text.trim(),
              address: _addressController.text.trim(),
              dni: _dniController.text.trim(),
              coords: _coordsController.text.trim(),
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
              billingFrequency: _billingFrequency,
              preferredPayDay: _preferredPayDay,
              isRestricted: _isRestricted,
              restrictionReason:
                  _restrictionReasonController.text.trim().isEmpty
                  ? null
                  : _restrictionReasonController.text.trim(),
              categoryId: _selectedCategoryId,
              createdAt: now,
              updatedAt: now,
            );

      final notifier = ref.read(customersProvider.notifier);
      final success = isEditing
          ? await notifier.updateCustomer(customer)
          : await notifier.addCustomer(customer);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(
                isEditing
                    ? S.of(context).customerUpdated
                    : S.of(context).customerCreated,
              ),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else {
          final error = ref.read(customersProvider).error;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(
                S
                    .of(context)
                    .genericError(
                      error == CustomerErrorCodes.hasActiveLoans
                          ? S.of(context).cannotDeactivateCustomerWithLoans
                          : error ?? S.of(context).unknownError,
                    ),
              ),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).genericError('$e')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        _updateState(() => _isLoading = false);
      }
    }
  }
}
