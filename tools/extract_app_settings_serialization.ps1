$file = 'lib/data/models/app_settings.dart'
$partFile = 'lib/data/models/app_settings_serialization.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Convert to database map')
$end = $text.IndexOf("  @override`r`n  List<Object?> get props", $start)
if ($end -lt 0) { $end = $text.IndexOf("  @override`n  List<Object?> get props", $start) }
if ($start -lt 0 -or $end -lt $start) { throw 'AppSettings serialization block not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace("  Map<String, dynamic> toMap() => <String, dynamic>{};`r`n`r`n  AppSettings copyWith({DateTime? updatedAt}) => this;`r`n`r`n  double getRemainingCapital(double capitalColocado) => 0;", $block)
$part = $part.Replace("  Map<String, dynamic> toMap() => <String, dynamic>{};`n`n  AppSettings copyWith({DateTime? updatedAt}) => this;`n`n  double getRemainingCapital(double capitalColocado) => 0;", $block)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
