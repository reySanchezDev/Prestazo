param([string]$File, [int]$Target = 300)
$lines = [System.Collections.Generic.List[string]](Get-Content -LiteralPath $File)
while ($lines.Count -gt $Target) {
  $index = -1
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ([string]::IsNullOrWhiteSpace($lines[$i])) { $index = $i; break }
  }
  if ($index -lt 0) { throw "Cannot reduce $File to $Target without removing code." }
  $lines.RemoveAt($index)
}
[IO.File]::WriteAllLines((Resolve-Path $File), $lines, [Text.UTF8Encoding]::new($false))
