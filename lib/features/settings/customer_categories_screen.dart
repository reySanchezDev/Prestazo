import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/customer_category.dart';
import 'package:prestamos_app/data/providers/customer_category_provider.dart';

part 'customer_categories_dialog.dart';

/// Pantalla para gestionar las categorÃƒÂ­as de los clientes (operaciones CRUD).
class CustomerCategoriesScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [CustomerCategoriesScreen].
  const CustomerCategoriesScreen({super.key});

  @override
  ConsumerState<CustomerCategoriesScreen> createState() =>
      _CustomerCategoriesScreenState();
}

class _CustomerCategoriesScreenState
    extends ConsumerState<CustomerCategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(customerCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).customerCategories)),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCategoryDialog,
        child: const Icon(Icons.add),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: AppText(S.of(context).genericError('$e'))),
        data: (categories) {
          if (categories.isEmpty) {
            return _buildEmptyState();
          }
          return _buildCategoryList(categories);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          AppText(
            S.of(context).noCategories,
            style: AppTypography.titleMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            S.of(context).noCategoriesHint,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(List<CustomerCategory> categories) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryCard(category);
      },
    );
  }

  Widget _buildCategoryCard(CustomerCategory category) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(category.colorHex) ?? AppColors.primary,
          child: AppText(
            category.name.isNotEmpty ? category.name[0].toUpperCase() : '?',
            style: TextStyle(
              color: AppColors.contrastTextOn(
                _parseColor(category.colorHex) ?? AppColors.primary,
              ),
            ),
          ),
        ),
        title: AppText(category.name),
        trailing: PopupMenuButton<String>(
          onSelected: (action) {
            if (action == 'edit') {
              _showCategoryDialog(category: category);
            } else if (action == 'delete') {
              _confirmDelete(category);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit),
                  const SizedBox(width: 8),
                  AppText(S.of(context).edit),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: AppColors.danger),
                  const SizedBox(width: 8),
                  AppText(
                    S.of(context).delete,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color? _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return null;
    try {
      final hex = hexColor.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } on Exception catch (_) {
      return null;
    }
  }

  Future<void> _confirmDelete(CustomerCategory category) async {
    // Check if category is in use
    final customers = await ref
        .read(customerCategoriesProvider.notifier)
        .getCustomersWithCategory(category.categoryId);

    if (customers.isNotEmpty) {
      if (!mounted) return;
      // Show warning dialog
      final customerCount = customers.length;
      final firstCustomer = customers.first as Customer;
      final message = customerCount == 1
          ? S.of(context).categoryInUseByOne(firstCustomer.displayName)
          : S.of(context).categoryInUseByMany(customerCount);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: AppText(S.of(context).categoryInUse),
          content: AppText(message),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: AppText(S.of(context).understood),
            ),
          ],
        ),
      );
      return;
    }

    // Confirm deletion
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(S.of(context).deleteCategory),
        content: AppText('${S.of(context).delete} "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: AppText(S.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: AppText(S.of(context).delete),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final success = await ref
          .read(customerCategoriesProvider.notifier)
          .delete(category.categoryId);

      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(S.of(context).categoryDeleted)),
        );
      }
    }
  }
}
