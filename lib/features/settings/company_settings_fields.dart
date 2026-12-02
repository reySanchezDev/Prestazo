part of 'company_settings_screen.dart';

// These methods are an extension of State and intentionally use its protected API.

/// UI field builders for company settings.
extension _CompanySettingsFields on _CompanySettingsScreenState {
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.info),
          const SizedBox(width: 12),
          Expanded(
            child: AppText(
              S.of(context).companyInfoHelp,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: AppText(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildFieldWithToggle({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppTextField(
              controller: controller,
              label: label,
              hint: hint,
              prefixIcon: icon,
              keyboardType: keyboardType ?? TextInputType.text,
              maxLines: maxLines,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              const SizedBox(height: 8),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.5),
                thumbColor: WidgetStatePropertyAll(
                  value ? Theme.of(context).colorScheme.primary : null,
                ),
              ),
              AppText(
                value ? S.of(context).visible : S.of(context).hidden,
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountryField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppTextField(
        controller: _countryController,
        label: S.of(context).countryOfOperation,
        hint: S.of(context).selectCountry,
        prefixIcon: Icons.public,
        readOnly: true,
        onTap: _pickCountry,
      ),
    );
  }

  Future<void> _pickCountry() async {
    final result = await context.push<String>('/settings/country-selection');
    if (result != null && mounted) {
      _updateState(() {
        _selectedCountryCode = result;
        final country = Country.tryParse(result);
        _countryController.text = country != null
            ? '${country.flagEmoji} ${country.name}'
            : result;
      });
    }
  }

  Widget _buildLogoField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _logoPathController,
                    label: S.of(context).logoPath,
                    hint: S.of(context).selectFile,
                    prefixIcon: Icons.image,
                    readOnly: true, // Only allow picking via button
                    onTap: _pickLogo,
                  ),
                ),
                IconButton(
                  onPressed: _pickLogo,
                  icon: const Icon(Icons.folder_open, color: AppColors.primary),
                  tooltip: S.of(context).selectImage,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              const SizedBox(height: 8),
              Switch(
                value: _showLogo,
                onChanged: (v) => _updateState(() => _showLogo = v),
                activeTrackColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.5),
                thumbColor: WidgetStatePropertyAll(
                  _showLogo ? Theme.of(context).colorScheme.primary : null,
                ),
              ),
              AppText(
                _showLogo ? S.of(context).visible : S.of(context).hidden,
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickLogo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png'],
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        // Simple validation check (FilePicker usually handles this but good to double check or if user manually pasted before readonly)
        if (!path.toLowerCase().endsWith('.png')) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: AppText(S.of(context).onlyPng),
                backgroundColor: AppColors.danger,
              ),
            );
          }
          return;
        }

        _updateState(() {
          _logoPathController.text = path;
          _showLogo = true; // Auto-enable visibility when selected
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText('${S.of(context).errorPickingImage} $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
