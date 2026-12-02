$path = 'lib/presentation/screens/payments/payment_form_standard.dart'
$lines = Get-Content $path
$start = ($lines | Select-String -SimpleMatch '    setState(() => _isLoading = true);').LineNumber - 1
$methodClose = $lines.Count - 2
if ($start -lt 0) { throw 'No se encontró el bloque de ejecución estándar.' }
$body = $lines[$start..($methodClose - 1)] | Where-Object { $_.Trim() -ne '' -and -not $_.Trim().StartsWith('//') }
$helper = @('part of ''payment_form_screen.dart'';', '', 'extension _PaymentFormStandardExecution on _PaymentFormScreenState {', '  Future<void> _executeStandardPayment(double amount) async {') + $body + @('  }', '}')
Set-Content -Path 'lib/presentation/screens/payments/payment_form_standard_execution.dart' -Value $helper -Encoding UTF8
$main = $lines[0..($start - 1)] + @('    await _executeStandardPayment(amount);') + $lines[$methodClose..($lines.Count - 1)]
Set-Content -Path $path -Value $main -Encoding UTF8
$screenPath = 'lib/presentation/screens/payments/payment_form_screen.dart'
$screen = Get-Content $screenPath
$screen = $screen -replace "part 'payment_form_standard.dart';", "part 'payment_form_standard.dart';`r`npart 'payment_form_standard_execution.dart';"
Set-Content -Path $screenPath -Value $screen -Encoding UTF8
