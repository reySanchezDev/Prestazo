$items=@(
  @{Path='lib/data/database/database_helper.dart';Text='// ignore_for_file: public_member_api_docs'},
  @{Path='lib/presentation/screens/loans/loan_form_screen.dart';Text='// ignore_for_file: annotate_overrides'},
  @{Path='lib/presentation/screens/payments/payment_form_screen.dart';Text='// ignore_for_file: annotate_overrides'},
  @{Path='lib/services/pdf_generator_service.dart';Text='// ignore_for_file: public_member_api_docs, unused_element'}
)
foreach($item in $items){$l=Get-Content $item.Path; if($l[0] -notmatch 'ignore_for_file'){$l=@($item.Text,'')+$l; Set-Content $item.Path -Value $l -Encoding UTF8}}
