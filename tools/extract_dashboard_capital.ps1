$file='lib/presentation/screens/dashboard/dashboard_kpi.dart'
$partFile='lib/presentation/screens/dashboard/dashboard_capital.dart'
$text=Get-Content -LiteralPath $file -Raw
$start=$text.IndexOf('  Widget _buildCapitalCard(')
if($start -lt 0){throw 'Dashboard capital block not found'}
$end=$text.Length
$block=$text.Substring($start,$end-$start).TrimEnd()
$text=$text.Remove($start,$end-$start)
[IO.File]::WriteAllText((Resolve-Path $file),$text,[Text.UTF8Encoding]::new($false))
$part=Get-Content -LiteralPath $partFile -Raw
$part=$part.Replace('  Widget _buildCapitalCard() => const SizedBox.shrink();',$block)
[IO.File]::WriteAllText((Resolve-Path $partFile),$part,[Text.UTF8Encoding]::new($false))
