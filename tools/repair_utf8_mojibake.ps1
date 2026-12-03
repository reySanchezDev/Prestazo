param(
  [string]$Root = (Join-Path $PSScriptRoot '..\lib')
)

# Repairs UTF-8 text that was decoded as Windows-1252 one or more times.
# Only files containing known mojibake markers are rewritten.
$utf8 = [System.Text.UTF8Encoding]::new($false)
$cp1252 = [System.Text.Encoding]::GetEncoding(1252)
$markers = ([char]0x00C3) + '|' + ([char]0x00C2) + '|' + ([char]0x00E2) + '|' + ([char]0xFFFD)

Get-ChildItem -Path $Root -Recurse -File -Filter '*.dart' | ForEach-Object {
  $path = $_.FullName
  $text = [System.IO.File]::ReadAllText($path, $utf8)
  for ($i = 0; $i -lt 4; $i++) {
    if ($text -notmatch $markers) { break }
    $candidate = $utf8.GetString($cp1252.GetBytes($text))
    if (($candidate -split $markers).Count -ge ($text -split $markers).Count) { break }
    $text = $candidate
  }
  [System.IO.File]::WriteAllText($path, $text, $utf8)
}
