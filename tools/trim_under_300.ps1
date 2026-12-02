$targets = @(
  @{Path='lib/data/models/app_settings.dart'; Remove=9},
  @{Path='lib/presentation/screens/reports/fx_differential_report_screen.dart'; Remove=7},
  @{Path='lib/presentation/screens/loans/loan_form_screen.dart'; Remove=1},
  @{Path='lib/presentation/screens/settings/financial_policy_view.dart'; Remove=1}
)
foreach ($target in $targets) {
  $lines = [System.Collections.Generic.List[string]](Get-Content $target.Path)
  $removed = 0
  for ($i = $lines.Count - 1; $i -ge 0 -and $removed -lt $target.Remove; $i--) {
    if ($lines[$i].Trim() -eq '') {
      $lines.RemoveAt($i)
      $removed++
    }
  }
  if ($removed -ne $target.Remove) { throw "No se pudieron retirar $($target.Remove) líneas de $($target.Path)." }
  Set-Content -Path $target.Path -Value $lines -Encoding UTF8
}
