function Insert-Build($mainPath, $viewPath, $partName, $classClosePattern) {
  $main=Get-Content $mainPath; $view=Get-Content $viewPath
  $start=($view|Select-String -SimpleMatch '  Widget build(BuildContext context)').LineNumber-1
  $end=$view.Count-2
  $main=$main|Where-Object{$_ -ne "part '$partName';"}
  $close=$main.Count-1
  $main=$main[0..($close-1)] + $view[$start..$end] + $main[$close..($main.Count-1)]
  Set-Content $mainPath -Value $main -Encoding UTF8
}
Insert-Build 'lib/presentation/screens/loans/loan_form_screen.dart' 'lib/presentation/screens/loans/loan_form_view.dart' 'loan_form_view.dart' '}'
Insert-Build 'lib/presentation/screens/payments/payment_form_screen.dart' 'lib/presentation/screens/payments/payment_form_view.dart' 'payment_form_view.dart' '}'
$p='lib/presentation/screens/payments/payment_form_screen.dart'; $l=Get-Content $p; $first=($l|Select-String -SimpleMatch '  @override'|Select-Object -First 1).LineNumber-1; $second=($l|Select-String -SimpleMatch '  @override'|Select-Object -Skip 1 -First 1).LineNumber-1; $end=($l|Select-String -SimpleMatch '  }'|Select-Object -Skip 1 -First 1).LineNumber-1; if($second -gt $first){$l=$l[0..($second-1)]+$l[($end+1)..($l.Count-1)]}; Set-Content $p -Value $l -Encoding UTF8
$db='lib/data/database/database_helper.dart'; $l=Get-Content $db; $at=($l|Select-String -SimpleMatch '  Future<void> _onOpen(Database db);').LineNumber-1; $decl=@('  Future<String> getDatabasePath();','  Future<void> _performV25Migration(Database db);','  Future<void> _performV25UpgradeTables(Database db);','  Future<void> _createIndexes(Database db);','  Future<void> _insertDefaultSettings(Database db);','  Future<int> fixInterestCalculations({Database? db});'); $l=$l[0..($at-1)]+$decl+$l[$at..($l.Count-1)]; Set-Content $db -Value $l -Encoding UTF8
$pdf='lib/services/pdf_generator_service.dart'; $l=Get-Content $pdf; $at=($l|Select-String -SimpleMatch '  String _getCurrencySymbol').LineNumber-1; $decl=@('  List<pw.Widget> _buildLoanStatementWidgets({required Loan loan, required Customer customer, required List<Payment> payments, required List<PaymentAllocation> allocations, required AppSettings settings, required Locale locale, required String currencySymbol});','  pw.Widget _buildReportHeader({required S s, required AppSettings settings, required Locale locale, required String title, String? subtitle});'); $l=$l[0..($at-1)]+$decl+$l[$at..($l.Count-1)]; Set-Content $pdf -Value $l -Encoding UTF8
