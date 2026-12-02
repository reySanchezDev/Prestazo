$paymentOriginal = @(git show HEAD:lib/presentation/screens/payments/payment_form_screen.dart)
$success = ($paymentOriginal | Select-String -SimpleMatch '  Future<void> _handleSuccessAndRefresh(').LineNumber - 1
$errorLine = ($paymentOriginal | Select-String -SimpleMatch '  void _handleError(Object e)').LineNumber - 1
$successFile = @('part of ''payment_form_screen.dart'';', '', 'extension _PaymentFormSuccess on _PaymentFormScreenState {') + $paymentOriginal[$success..($errorLine - 1)] + '}'
Set-Content -Path 'lib/presentation/screens/payments/payment_form_success.dart' -Value $successFile -Encoding UTF8
$life = Get-Content 'lib/presentation/screens/payments/payment_form_lifecycle.dart'
$load = ($life | Select-String -SimpleMatch '  Future<void> _loadOfficialRate()').LineNumber - 1
$life = @($life[0..2]) + $life[$load..($life.Count - 1)]
Set-Content -Path 'lib/presentation/screens/payments/payment_form_lifecycle.dart' -Value $life -Encoding UTF8
$init = ($paymentOriginal | Select-String -SimpleMatch '  @override' | Select-Object -Skip 1 -First 1).LineNumber - 1
$initEnd = ($paymentOriginal | Select-String -SimpleMatch '  Future<void> _loadOfficialRate()').LineNumber - 1
$screenPath='lib/presentation/screens/payments/payment_form_screen.dart'; $screen=Get-Content $screenPath; $dispose=($screen|Select-String -SimpleMatch '  @override'|Select-Object -Last 1).LineNumber-1; $screen=$screen[0..($dispose-1)] + $paymentOriginal[$init..($initEnd-1)] + $screen[$dispose..($screen.Count-1)]; Set-Content -Path $screenPath -Value $screen -Encoding UTF8
$loanPath='lib/presentation/screens/loans/loan_form_screen.dart'; $loan=Get-Content $loanPath; $loan = $loan | Select-Object -Unique; Set-Content -Path $loanPath -Value $loan -Encoding UTF8
