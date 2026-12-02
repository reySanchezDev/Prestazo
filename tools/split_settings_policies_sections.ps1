$path = 'lib/presentation/screens/settings/settings_policies.dart'
$lines = Get-Content $path
$children = ($lines | Select-String -SimpleMatch '        children: [' | Select-Object -First 1).LineNumber - 1
$tolerance = ($lines | Select-String -Pattern '          // .*tolerancia' | Select-Object -First 1).LineNumber - 1
$collection = ($lines | Select-String -SimpleMatch '          // Collection Plan Days').LineNumber - 1
$payment = ($lines | Select-String -SimpleMatch '          // Payment Order Header with Info').LineNumber - 1
$childrenClose = ($lines | Select-String -SimpleMatch '        ],' | Select-Object -Last 1).LineNumber - 1
if ($children -lt 0 -or $tolerance -lt 0 -or $collection -lt 0 -or $childrenClose -lt 0) { throw 'No se encontraron las secciones de políticas.' }
function Write-Section($name, $from, $to) {
  $value = @('part of ''settings_screen.dart'';', '', "extension _$name on _SettingsScreenState {", "  List<Widget> _$name() => [") + $lines[$from..$to] + @('  ];', '}')
  Set-Content -Path "lib/presentation/screens/settings/$name.dart" -Value $value -Encoding UTF8
}
Write-Section 'settings_policy_general' ($children + 1) ($tolerance - 1)
Write-Section 'settings_policy_tolerance' $tolerance ($collection - 1)
Write-Section 'settings_policy_collection_order' $collection ($childrenClose - 1)
$main = $lines[0..$children] + @('          ..._settings_policy_general(),', '          ..._settings_policy_tolerance(),', '          ..._settings_policy_collection_order(),') + $lines[$childrenClose..($lines.Count - 1)]
Set-Content -Path $path -Value $main -Encoding UTF8
$screenPath = 'lib/presentation/screens/settings/settings_screen.dart'
$screen = Get-Content $screenPath
$screen = $screen -replace "part 'settings_policies.dart';", "part 'settings_policies.dart';`r`npart 'settings_policy_general.dart';`r`npart 'settings_policy_tolerance.dart';`r`npart 'settings_policy_collection_order.dart';"
Set-Content -Path $screenPath -Value $screen -Encoding UTF8
