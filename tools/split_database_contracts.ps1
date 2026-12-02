$path='lib/data/database/database_helper.dart'; $lines=Get-Content $path
$base=($lines|Select-String -SimpleMatch 'abstract class DatabaseHelperBase').LineNumber-1
$close=$lines.Count-1
$abstract=$lines[$base..$close]
$contractStart=($abstract|Select-String -SimpleMatch '  Future<void> _onOpen').LineNumber-1
$contract=$abstract[$contractStart..($abstract.Count-1)]
$contract=@('part of ''database_helper.dart'';','', 'mixin DatabaseContracts {') + $contract[0..($contract.Count-2)] + @('}')
Set-Content 'lib/data/database/database_contracts.dart' -Value $contract -Encoding UTF8
$body=$abstract[0..($contractStart-1)]
$body[0]='abstract class DatabaseHelperBase with DatabaseContracts {'
$main=$lines[0..($base-1)] + $body
Set-Content $path -Value $main -Encoding UTF8
$screen='lib/data/database/database_helper.dart'; $l=Get-Content $screen; $at=($l|Select-String -SimpleMatch "part 'database_open.dart';").LineNumber-1; $l=$l[0..($at-1)] + "part 'database_contracts.dart';" + $l[$at..($l.Count-1)]; Set-Content $screen -Value $l -Encoding UTF8
