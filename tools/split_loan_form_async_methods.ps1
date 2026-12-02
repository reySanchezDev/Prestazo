$path='lib/presentation/screens/loans/loan_form_screen.dart'; $lines=Get-Content $path
$start=($lines|Select-String -SimpleMatch '  Future<void> _loadDefaultFrequency()').LineNumber-1
$dispose=($lines|Select-String -SimpleMatch '  void dispose()').LineNumber-1
$body=@('part of ''loan_form_screen.dart'';','', 'extension _LoanFormAsyncMethods on _LoanFormScreenState {') + $lines[$start..($dispose-1)] + '}'
Set-Content 'lib/presentation/screens/loans/loan_form_async_methods.dart' -Value $body -Encoding UTF8
$main=$lines[0..($start-1)] + $lines[$dispose..($lines.Count-1)]
$at=($main|Select-String -SimpleMatch "part 'loan_form_submission.dart';").LineNumber-1
$main=$main[0..($at-1)] + "part 'loan_form_async_methods.dart';" + $main[$at..($main.Count-1)]
Set-Content $path -Value $main -Encoding UTF8
