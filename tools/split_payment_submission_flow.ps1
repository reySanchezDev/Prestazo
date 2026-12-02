$path = 'lib/presentation/screens/payments/payment_form_submission.dart'
$lines = Get-Content $path
function Find([string]$text) {
  $m = $lines | Select-String -SimpleMatch $text | Select-Object -First 1
  if (-not $m) { throw "No se encontró: $text" }
  return $m.LineNumber - 1
}
$submitStart = Find '  Future<void> _submitPayment()'
$recoveryStart = Find "    if (_declaredType == 'RECOVERY')"
$recoveryEnd = Find '    // --- RECOVERY LOGIC END ---'
$standardStart = Find '    // Use centralized validation service'
$successStart = Find '  Future<void> _handleSuccessAndRefresh('

$recoveryBody = @('part of ''payment_form_screen.dart'';', '', 'extension _PaymentFormRecovery on _PaymentFormScreenState {', '  Future<void> _submitRecovery(double amount, S l10n) async {') + $lines[$recoveryStart..($recoveryEnd - 1)] + @('  }', '}')
$standardBody = @('part of ''payment_form_screen.dart'';', '', 'extension _PaymentFormStandard on _PaymentFormScreenState {', '  Future<void> _submitStandard(double amount, S l10n) async {') + $lines[$standardStart..($successStart - 2)] + @('  }', '}')
$successBody = @('part of ''payment_form_screen.dart'';', '') + $lines[$successStart..($lines.Count - 2)] + @('}')
Set-Content -Path 'lib/presentation/screens/payments/payment_form_recovery.dart' -Value $recoveryBody -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/payments/payment_form_standard.dart' -Value $standardBody -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/payments/payment_form_success.dart' -Value $successBody -Encoding UTF8

$compact = @(
  '  Future<void> _submitPayment() async {',
  '    final l10n = S.of(context);',
  '    if (!_formKey.currentState!.validate()) return;',
  '    _calculateAllocation();',
  '    if (_selectedLoan == null) {',
  '      ScaffoldMessenger.of(context).showSnackBar(',
  '        SnackBar(content: Text(l10n.selectALoan)),',
  '      );',
  '      return;',
  '    }',
  '    final amount = double.parse(_amountController.text.replaceAll('','', ''''));',
  '    if (_declaredType == ''RECOVERY'') {',
  '      await _submitRecovery(amount, l10n);',
  '      return;',
  '    }',
  '    await _submitStandard(amount, l10n);',
  '  }'
)
$main = $lines[0..($submitStart - 1)] + $compact + $lines[$successStart..($successStart - 1)]
$screenPath = 'lib/presentation/screens/payments/payment_form_screen.dart'
$screen = Get-Content $screenPath
$screen = $screen -replace "part 'payment_form_submission.dart';", "part 'payment_form_submission.dart';`r`npart 'payment_form_recovery.dart';`r`npart 'payment_form_standard.dart';`r`npart 'payment_form_success.dart';"
Set-Content -Path $screenPath -Value $screen -Encoding UTF8
Set-Content -Path $path -Value $main -Encoding UTF8
