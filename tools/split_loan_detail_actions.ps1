$path = 'lib/presentation/screens/loans/loan_detail_actions.dart'
$main = Get-Content $path
$marker = ($main | Select-String -SimpleMatch 'Future<void> _shareStatement(').LineNumber
if (-not $marker) { throw 'No se encontró el inicio de las acciones de comprobantes.' }
$header = $main[0..($marker - 2)]
$receiptActions = @('part of ''loan_detail_screen.dart'';', '') + $main[($marker - 1)..($main.Count - 1)]
Set-Content -Path $path -Value $header -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/loans/loan_detail_receipt_actions.dart' -Value $receiptActions -Encoding UTF8
$screen = Get-Content 'lib/presentation/screens/loans/loan_detail_screen.dart'
$partLine = ($screen | Select-String -SimpleMatch "part 'loan_detail_actions.dart';").LineNumber
$screen = $screen[0..($partLine - 1)] + "part 'loan_detail_receipt_actions.dart';" + $screen[$partLine..($screen.Count - 1)]
Set-Content -Path 'lib/presentation/screens/loans/loan_detail_screen.dart' -Value $screen -Encoding UTF8
