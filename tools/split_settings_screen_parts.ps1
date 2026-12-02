$path = 'lib/presentation/screens/settings/settings_screen.dart'
$lines = Get-Content $path
$names = @(
  @{Name='settings_company'; Text='  Widget _buildCompanyCard()'},
  @{Name='settings_monetary'; Text='  Widget _buildMonetaryCard()'},
  @{Name='settings_validations'; Text='  Widget _buildValidationsCard()'},
  @{Name='settings_catalog'; Text='  Widget _buildCatalogCard()'},
  @{Name='settings_policies'; Text='  Widget _buildPoliciesCard()'},
  @{Name='settings_sequences'; Text='  Widget _buildSequencesCard()'},
  @{Name='settings_loan_number'; Text='  Future<void> _saveLoanNumber()'},
  @{Name='settings_receipt_number'; Text='  Future<void> _saveReceiptNumber()'},
  @{Name='settings_report'; Text='  Widget _buildReportSettingsCard()'},
  @{Name='settings_maintenance'; Text='  Widget _buildMaintenanceCard()'},
  @{Name='settings_deletion_options'; Text='  Future<void> _showDeletionOptions()'},
  @{Name='settings_deletion_execute'; Text='  Future<void> _confirmAndExecuteDeletion(String option)'},
  @{Name='settings_error_dialog'; Text='  void _showErrorDialog(String title, String message)'},
  @{Name='settings_appearance'; Text='  Widget _buildAppearanceCard()'},
  @{Name='settings_language'; Text='  Widget _buildLanguageSelector()'},
  @{Name='settings_about'; Text='  Widget _buildAboutCard()'},
  @{Name='settings_payment_order'; Text='  void _showPaymentOrderDialog()'},
  @{Name='settings_backups_view'; Text='  Future<void> _viewBackups()'},
  @{Name='settings_backup_date'; Text='  String _formatBackupDate(DateTime date)'},
  @{Name='settings_backup_restore_picker'; Text='  Future<void> _pickAndRestoreBackup()'},
  @{Name='settings_backup_restore'; Text='  void _restoreBackup()'},
  @{Name='settings_recalculate'; Text='  void _recalculatePortfolio()'},
  @{Name='settings_backup_folder'; Text='  Future<void> _pickBackupFolder()'},
  @{Name='settings_export'; Text='  void _showExportDialog()'},
  @{Name='settings_backup_execute'; Text='  Future<void> _performBackup({'},
  @{Name='settings_file_exists'; Text='  Future<void> _showFileExistsDialog()'}
)
$starts = @()
foreach ($item in $names) {
  $match = $lines | Select-String -SimpleMatch $item.Text | Select-Object -First 1
  if (-not $match) { throw "No se encontró: $($item.Text)" }
  $starts += @{Name=$item.Name; Index=$match.LineNumber - 1}
}
$first = $starts[0].Index
$used = @{}
for ($i=0; $i -lt $starts.Count; $i++) {
  $from = $starts[$i].Index
  $to = if ($i -lt $starts.Count - 1) { $starts[$i + 1].Index - 1 } else { $lines.Count - 2 }
  $body = @('part of ''settings_screen.dart'';', '', "extension _$($starts[$i].Name) on _SettingsScreenState {") + $lines[$from..$to] + '}'
  Set-Content -Path "lib/presentation/screens/settings/$($starts[$i].Name).dart" -Value $body -Encoding UTF8
  for ($j=$from; $j -le $to; $j++) { $used[$j] = $true }
}
$main = @()
for ($i=0; $i -lt $lines.Count; $i++) { if (-not $used.ContainsKey($i)) { $main += $lines[$i] } }
$importsEnd = ($main | Select-String -Pattern '^import ' | Select-Object -Last 1).LineNumber
$parts = $starts | ForEach-Object { "part '$($_.Name).dart';" }
$main = $main[0..($importsEnd - 1)] + '' + $parts + $main[$importsEnd..($main.Count - 1)]
Set-Content -Path $path -Value $main -Encoding UTF8
