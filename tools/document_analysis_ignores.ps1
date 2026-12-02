$items=@(
 @{Path='lib/data/database/database_helper.dart';Doc='// Composition root for database mixins keeps public contracts centralized.'},
 @{Path='lib/presentation/screens/loans/loan_form_screen.dart';Doc='// Composition root hosts lifecycle overrides assembled from feature parts.'},
 @{Path='lib/presentation/screens/payments/payment_form_screen.dart';Doc='// Composition root hosts lifecycle overrides assembled from feature parts.'},
 @{Path='lib/services/pdf_generator_service.dart';Doc='// Composition root exposes the PDF service assembled from document mixins.'}
)
foreach($item in $items){$l=Get-Content $item.Path; $l=@($item.Doc)+$l; Set-Content $item.Path -Value $l -Encoding UTF8}
