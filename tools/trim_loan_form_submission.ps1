$path = 'lib/presentation/screens/loans/loan_form_submission.dart'
$lines = Get-Content $path
$catch = ($lines | Select-String -SimpleMatch '    } on Exception catch (e) {' | Select-Object -First 1).LineNumber - 1
$finally = ($lines | Select-String -SimpleMatch '    } finally {' | Select-Object -First 1).LineNumber - 1
if ($catch -lt 0 -or $finally -lt 0) { throw 'No se encontró el bloque de error/finally.' }
$replacement = @(
  '    } on Exception catch (e) {',
  '      if (mounted) _showLoanCreationError(e);'
)
$new = $lines[0..($catch - 1)] + $replacement + $lines[$finally..($lines.Count - 1)]
$new = $new | Where-Object { $_.Trim() -ne '' -and -not $_.Trim().StartsWith('//') }
Set-Content -Path $path -Value $new -Encoding UTF8

$helper = @(
  "part of 'loan_form_screen.dart';",
  '',
  'extension _LoanFormSubmissionErrors on _LoanFormScreenState {',
  '  void _showLoanCreationError(Object error) {',
  '    if (!mounted) return;',
  '    ScaffoldMessenger.of(context).showSnackBar(',
  '      SnackBar(',
  '        content: Text(S.of(context).genericError(error.toString())),',
  '        backgroundColor: Theme.of(context).colorScheme.error,',
  '      ),',
  '    );',
  '  }',
  '}'
)
Set-Content -Path 'lib/presentation/screens/loans/loan_form_submission_errors.dart' -Value $helper -Encoding UTF8
$screenPath = 'lib/presentation/screens/loans/loan_form_screen.dart'
$screen = Get-Content $screenPath
$screen = $screen -replace "part 'loan_form_view.dart';", "part 'loan_form_view.dart';`r`npart 'loan_form_submission_errors.dart';"
Set-Content -Path $screenPath -Value $screen -Encoding UTF8
