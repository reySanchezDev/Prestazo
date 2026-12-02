$file = 'lib/services/billing_cycle_service.dart'
$generationFile = 'lib/services/billing_cycle_generation.dart'
$scheduleFile = 'lib/services/billing_cycle_schedule.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Generate all missing cycles')
$end = $text.IndexOf('  /// Generate initial schedule', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Billing generation block not found' }
$generation = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('  /// Generate initial schedule')
$end = $text.IndexOf('  /// Calculate the next due date', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Billing schedule block not found' }
$schedule = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$g = Get-Content -LiteralPath $generationFile -Raw
$g = $g.Replace('  LoanRepository get _loanRepo;', "  LoanRepository get _loanRepo;`n`n$generation")
[IO.File]::WriteAllText((Resolve-Path $generationFile), $g, [Text.UTF8Encoding]::new($false))
$s = Get-Content -LiteralPath $scheduleFile -Raw
$s = $s.Replace('  PaymentPlanRepository get _planRepo;', "  PaymentPlanRepository get _planRepo;`n`n$schedule")
[IO.File]::WriteAllText((Resolve-Path $scheduleFile), $s, [Text.UTF8Encoding]::new($false))
