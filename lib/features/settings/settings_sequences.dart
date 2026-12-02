part of 'settings_screen.dart';

extension _SettingsSequences on _SettingsScreenState {
  Widget _buildSequencesCard() {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header for Sequences Info
            Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).sequencesTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).sequencesTitle,
                      info: S.of(context).sequencesDescription,
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Loan Sequence
            AppText(
              S.of(context).lastLoanGenerated,
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 4),
            AppText(
              S.of(context).nextLoanSequenceDesc,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _loanNumberController,
              keyboardType: TextInputType.text, // Allow alphanumeric
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                prefixText: '# ',
                hintText: S.of(context).loanNumberHint,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.save_rounded,
                    color: AppColors.success,
                  ),
                  onPressed: _saveLoanNumber,
                ),
              ),
              onSubmitted: (_) => _saveLoanNumber(),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(),
            ),

            // Receipt Sequence
            AppText(
              S.of(context).lastReceiptGenerated,
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 4),
            AppText(
              S.of(context).nextReceiptSequenceDesc,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _receiptNumberController,
              keyboardType: TextInputType.text, // Allow alphanumeric
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                prefixText: '# ',
                hintText: S.of(context).receiptNumberHint,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.save_rounded,
                    color: AppColors.success,
                  ),
                  onPressed: _saveReceiptNumber,
                ),
              ),
              onSubmitted: (_) => _saveReceiptNumber(),
            ),
          ],
        ),
      ),
    );
  }
}
