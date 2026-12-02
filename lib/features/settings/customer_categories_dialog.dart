part of 'customer_categories_screen.dart';

// Methods remain in the same library to preserve private state access.
extension _CustomerCategoryDialog on _CustomerCategoriesScreenState {
  Future<void> _showCategoryDialog({CustomerCategory? category}) async {
    final isEditing = category != null;
    final nameController = TextEditingController(text: category?.name ?? '');
    final formKey = GlobalKey<FormState>();
    var selectedColorHex = category?.colorHex;

    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: AppText(
            isEditing ? S.of(context).editCategory : S.of(context).addCategory,
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: S.of(context).categoryName,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return S.of(context).categoryRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppText(
                      S.of(context).colorSelector,
                      style: AppTypography.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ColorPicker(
                      color: selectedColorHex != null
                          ? _parseColor(selectedColorHex) ??
                                AppColors.selectionFallback
                          : AppColors.selectionFallback,
                      onColorChanged: (Color color) {
                        setDialogState(() {
                          selectedColorHex = color
                              .toARGB32()
                              .toRadixString(16)
                              .padLeft(8, '0')
                              .substring(2)
                              .toUpperCase();
                        });
                      },
                      width: 28,
                      height: 28,
                      borderRadius: 14,
                      spacing: 6,
                      runSpacing: 6,
                      wheelDiameter: 140,
                      wheelWidth: 12,
                      enableShadesSelection: false,
                      pickersEnabled: const <ColorPickerType, bool>{
                        ColorPickerType.wheel: true,
                        ColorPickerType.accent: false,
                        ColorPickerType.primary: false,
                        ColorPickerType.custom: false,
                        ColorPickerType.customSecondary: false,
                      },
                      showColorCode: true,
                      colorCodeHasColor: true,
                      copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                        copyFormat: ColorPickerCopyFormat.hexRRGGBB,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: AppText(S.of(context).cancel),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, {
                    'name': nameController.text.trim(),
                    'color': selectedColorHex,
                  });
                }
              },
              child: AppText(S.of(context).save),
            ),
          ],
        ),
      ),
    );

    if (result != null &&
        result['name'] != null &&
        result['name']!.isNotEmpty) {
      final name = result['name']!;
      final colorHex = result['color'];

      if (isEditing) {
        await ref
            .read(customerCategoriesProvider.notifier)
            .updateCategory(category.copyWith(name: name, colorHex: colorHex));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).categoryUpdated)),
          );
        }
      } else {
        await ref
            .read(customerCategoriesProvider.notifier)
            .add(name: name, colorHex: colorHex);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).categoryCreated)),
          );
        }
      }
    }
  }
}
