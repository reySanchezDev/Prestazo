part of 'loan_form_screen.dart';

extension _LoanFormSubmissionErrors on _LoanFormScreenState {
  void _showLoanCreationError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(S.of(context).genericError(error.toString())),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
