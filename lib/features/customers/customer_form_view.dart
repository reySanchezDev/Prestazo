part of 'customer_form_screen.dart';

// This extension is the same State implementation split across a library part.

/// Customer form view extracted from the state class.
extension _CustomerFormView on _CustomerFormScreenState {
  Widget _buildCustomerView(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.value;
    final l10n = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: AppText(
          isEditing ? S.of(context).editCustomer : S.of(context).newCustomer,
        ),
      ),
      body: _isLoading && isEditing
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Category dropdown (first field per requirement)
                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),

                  // Name field
                  AppTextField(
                    label: l10n.customerFullNameRequired,
                    hint: l10n.customerNameHint,
                    prefixIcon: Icons.person,
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.nameRequired;
                      }
                      if (value.trim().length < 2) {
                        return l10n.nameTooShort;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // DNI Field
                  AppTextField(
                    label: l10n.customerDniRequired,
                    hint: settings?.dniMask ?? l10n.dniExample,
                    controller: _dniController,
                    prefixIcon: Icons.badge_outlined,
                    textInputAction: TextInputAction.next,
                    inputFormatters:
                        (settings != null &&
                            settings.dniMask != null &&
                            settings.dniMask!.isNotEmpty)
                        ? [
                            MaskTextInputFormatter(
                              mask: settings.dniMask,
                              filter: {
                                '#': RegExp('[0-9]'),
                                '@': RegExp('[a-zA-Z]'),
                                '*': RegExp('.'),
                              },
                            ),
                          ]
                        : null,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.dniRequired;
                      }

                      // Format validation
                      if (settings != null &&
                          settings.validateDniFormat &&
                          settings.dniMask != null &&
                          settings.dniMask!.isNotEmpty) {
                        final mask = settings.dniMask!;
                        final input = value.trim();

                        // Mask length check
                        if (input.length != mask.length) {
                          return l10n.dniFormatError(mask);
                        }

                        // Character check
                        for (var i = 0; i < mask.length; i++) {
                          final maskChar = mask[i];
                          final inputChar = input[i];

                          if (maskChar == '#') {
                            if (!RegExp(r'\d').hasMatch(inputChar)) {
                              return l10n.dniDigitAt(i + 1);
                            }
                          } else if (maskChar == '@') {
                            if (!RegExp('[a-zA-Z]').hasMatch(inputChar)) {
                              return l10n.dniLetterAt(i + 1);
                            }
                          } else if (maskChar == '*') {
                            // Any char allowed
                          } else {
                            // Separator
                            if (inputChar != maskChar) {
                              return l10n.dniSeparatorAt(maskChar, i + 1);
                            }
                          }
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Alias field (Optional)
                  AppTextField(
                    label: l10n.customerAlias,
                    hint: l10n.aliasHint,
                    controller: _aliasController,
                    prefixIcon: Icons.face,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Phone field
                  AppTextField(
                    label: l10n.customerPhoneRequired,
                    hint: l10n.phoneHint,
                    controller: _phoneController,
                    prefixIcon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.phoneRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Address field
                  AppTextField(
                    label: l10n.customerAddressRequired,
                    hint: l10n.addressHint,
                    controller: _addressController,
                    prefixIcon: Icons.location_on,
                    textInputAction: TextInputAction.next,
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.addressRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // PIN (Coords) Field (Optional)
                  AppTextField(
                    label: l10n.pinCoordinates,
                    hint: l10n.pinHint,
                    controller: _coordsController,
                    prefixIcon: Icons.pin_drop,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 24),

                  // Preferred pay day (Optional)
                  AppTextField(
                    label: l10n.preferredPaymentDay,
                    hint: l10n.preferredPaymentDayHint,
                    controller: _payDayController,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.calendar_today,
                    onChanged: (value) {
                      final day = int.tryParse(value);
                      if (day != null && day >= 1 && day <= 31) {
                        _preferredPayDay = day;
                      } else {
                        _preferredPayDay = null;
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      final day = int.tryParse(value);
                      if (day == null || day < 1 || day > 31) {
                        return l10n.invalidPaymentDay;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Notes field (Optional)
                  AppTextField(
                    label: l10n.customerNotes,
                    hint: l10n.customerNotesHint,
                    controller: _notesController,
                    prefixIcon: Icons.note,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Restriction fields (Only enabled in Edit mode)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isEditing
                          ? AppColors.danger.withValues(alpha: 0.05)
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest
                                .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: isEditing
                          ? Border.all(
                              color: AppColors.danger.withValues(alpha: 0.2),
                            )
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _isRestricted,
                              onChanged: isEditing
                                  ? (value) {
                                      _updateState(() {
                                        _isRestricted = value ?? false;
                                      });
                                    }
                                  : null,
                            ),
                            Expanded(
                              child: AppText(
                                l10n.doNotLendCustomer,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_isRestricted || isEditing)
                          AppTextField(
                            label: l10n.restrictionReason,
                            hint: l10n.restrictionReasonHint,
                            controller: _restrictionReasonController,
                            prefixIcon: Icons.warning_amber,
                            maxLines: 2,
                            enabled: isEditing,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit button
                  AppButton(
                    label: isEditing
                        ? S.of(context).save
                        : S.of(context).createCustomer,
                    isFullWidth: true,
                    isLoading: _isLoading,
                    onPressed: _submitForm,
                  ),
                ],
              ),
            ),
    );
  }
}
