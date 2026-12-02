part of 'loan_edit_screen.dart';

/// Main loan edit view.
extension _LoanEditView on _LoanEditScreenState {
  Widget _buildLoanEditView(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: AppText(S.of(context).error)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                AppText(
                  _errorMessage!,
                  style: AppTypography.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: S.of(context).cancelReturn,
                  onPressed: () => context.pop(),
                  variant: AppButtonVariant.secondary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isLoaded) {
      return Scaffold(
        appBar: AppBar(title: AppText(S.of(context).editLoan)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: AppText(S.of(context).editLoan),
        // REMOVED Top Save Button as requested
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Loan info (read-only)
            _buildLoanInfoCard(),
            const SizedBox(height: 24),

            // Editable fields
            AppText(
              S.of(context).editableFields,
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildEditableFieldsCard(),
            const SizedBox(height: 32),

            // Save button (Bottom only)
            AppButton(
              label: S.of(context).recalculateAndSave,
              icon: Icons.save,
              isFullWidth: true,
              isLoading: _isLoading,
              onPressed: _saveLoan,
            ),
          ],
        ),
      ),
    );
  }
}
