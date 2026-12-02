$files = Get-ChildItem 'lib/data/database/database_*_chunk_*.dart'
foreach ($file in $files) {
  $lines = Get-Content $file.FullName
  $name = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
  $lines[2] = "extension _${name}_part on DatabaseHelper {"
  $doc = $lines | Select-String -Pattern '^  ///' | Select-Object -First 1
  if ($doc) {
    $idx = $doc.LineNumber - 1
    $lines = $lines[0..($idx - 1)]
    if ($lines.Count -gt 0 -and $lines[$lines.Count - 1].Trim() -eq '}') {
      $lines = $lines[0..($lines.Count - 2)]
    }
    $lines += '  }'
    $lines += '}'
  }
  if ($lines.Count -ge 4 -and $lines[$lines.Count - 3].Trim() -eq '' -and $lines[$lines.Count - 2].Trim() -eq '}' -and $lines[$lines.Count - 1].Trim() -eq '}') {
    $lines = $lines[0..($lines.Count - 3)] + $lines[($lines.Count - 1)..($lines.Count - 1)]
  }
  Set-Content -Path $file.FullName -Value $lines -Encoding UTF8
}
