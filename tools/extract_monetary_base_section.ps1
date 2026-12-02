$file = 'lib/presentation/screens/settings/monetary_settings_view.dart'
$partFile = 'lib/presentation/screens/settings/monetary_settings_base_section.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('              // 1. Base Configuration Section')
$end = $text.IndexOf('              const SizedBox(height: 24),`r`n              // 2. Currency Center Section', $start)
if ($end -lt 0) { $end = $text.IndexOf("              const SizedBox(height: 24),`n              // 2. Currency Center Section", $start) }
if ($start -lt 0 -or $end -lt $start) { throw 'Monetary base section not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, '              ..._buildBaseSection(context, settings, currencySymbol),')
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$method = @"
  List<Widget> _buildBaseSection(
    BuildContext context,
    AppSettings settings,
    String currencySymbol,
  ) => <Widget>[
$block
  ];
"@
$part = $part.Replace('  ) => <Widget>[];', $method.TrimEnd())
$part = $part.Replace("part of 'monetary_settings_screen.dart';", "part of 'monetary_settings_screen.dart';`n`n// This extension is the same State implementation split across a library part.`n// ignore_for_file: invalid_use_of_protected_member")
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
