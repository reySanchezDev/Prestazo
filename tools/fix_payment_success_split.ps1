$submission = 'lib/presentation/screens/payments/payment_form_submission.dart'
$lines = Get-Content $submission
$success = ($lines | Select-String -SimpleMatch '  Future<void> _handleSuccessAndRefresh(').LineNumber - 1
if ($success -lt 0) { throw 'No se encontró _handleSuccessAndRefresh.' }
$method = $lines[$success..($lines.Count - 2)]
$successFile = @('part of ''payment_form_screen.dart'';', '', 'extension _PaymentFormSuccess on _PaymentFormScreenState {') + $method + '}'
Set-Content -Path 'lib/presentation/screens/payments/payment_form_success.dart' -Value $successFile -Encoding UTF8
$submissionValue = @($lines[0..($success - 1)], '  }', '}')
Set-Content -Path $submission -Value $submissionValue -Encoding UTF8
