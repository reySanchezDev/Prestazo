$file = 'lib/data/models/app_settings.dart'
$partFile = 'lib/data/models/app_settings_serialization.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Create from database map')
$end = $text.IndexOf('  /// Identificador', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'AppSettings fromMap block not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$factoryStart = $block.IndexOf('  factory AppSettings.fromMap')
$factory = $block.Substring($factoryStart).Trim()
$factory = $factory.Replace('factory AppSettings.fromMap', 'static AppSettings fromMap')
$part = Get-Content -LiteralPath $partFile -Raw
$placeholder = '  static AppSettings fromMap(Map<String, dynamic> map) =>`r`n      AppSettings(createdAt: DateTime.now(), updatedAt: DateTime.now());'
$part = $part.Replace($placeholder, $factory)
$placeholderLf = "  static AppSettings fromMap(Map<String, dynamic> map) =>`n      AppSettings(createdAt: DateTime.now(), updatedAt: DateTime.now());"
$part = $part.Replace($placeholderLf, $factory)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
$replacement = "  /// Create from database map`n  factory AppSettings.fromMap(Map<String, dynamic> map) =>`n      AppSettingsFactory.fromMap(map);`n`n"
$text = $text.Remove($start, $end - $start).Insert($start, $replacement)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
