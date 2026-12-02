$path='lib/presentation/screens/loans/loan_form_screen.dart'
git show HEAD:lib/presentation/screens/loans/loan_form_screen.dart | Set-Content $path -Encoding UTF8
powershell -ExecutionPolicy Bypass -File .\tools\split_loan_form_parts.ps1
powershell -ExecutionPolicy Bypass -File .\tools\split_loan_form_fields.ps1
powershell -ExecutionPolicy Bypass -File .\tools\split_loan_form_view.ps1
powershell -ExecutionPolicy Bypass -File .\tools\trim_loan_form_submission.ps1
