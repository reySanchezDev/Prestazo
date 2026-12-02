part of 'settings_screen.dart';

extension _SettingsReport on _SettingsScreenState {
  Widget _buildReportSettingsCard() {
    return AppCard(
      child: Column(
        children: [
          // Header for Report Settings Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).reportSettings,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).reportSettingsTitle,
                      info: S.of(context).reportSettingsDescription,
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
          ),

          // Report Currency with Info
          const Divider(height: 1),
          // Disbursement Signatures
          SwitchListTile(
            title: AppText(S.of(context).showDisbursementSignatures),
            value: _showDisbursementSignatures,
            onChanged: (v) {
              _updateState(() => _showDisbursementSignatures = v);
              _saveSetting('show_disbursement_signatures', v ? 1 : 0);
            },
          ),
          // Payment Signatures
          SwitchListTile(
            title: AppText(S.of(context).showPaymentSignatures),
            value: _showPaymentSignatures,
            onChanged: (v) {
              _updateState(() => _showPaymentSignatures = v);
              _saveSetting('show_payment_signatures', v ? 1 : 0);
            },
          ),
          const Divider(),

          // Disbursement Legend Toggle
          SwitchListTile(
            title: AppText(S.of(context).showLegend),
            subtitle: AppText(S.of(context).disbursementLegend),
            value: _showDisbursementLegend,
            onChanged: (v) {
              _updateState(() => _showDisbursementLegend = v);
              _saveSetting('show_disbursement_legend', v ? 1 : 0);
            },
          ),

          // Disbursement Legend Text Field (visible if toggle on)
          if (_showDisbursementLegend)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _disbursementLegendController,
                decoration: InputDecoration(
                  hintText: S.of(context).legendHint,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check, color: AppColors.success),
                    onPressed: () => _saveSetting(
                      'disbursement_legend',
                      _disbursementLegendController.text.trim(),
                    ),
                  ),
                ),
                onSubmitted: (v) =>
                    _saveSetting('disbursement_legend', v.trim()),
              ),
            ),

          const Divider(),

          // Payment Legend Toggle
          SwitchListTile(
            title: AppText(S.of(context).showLegend),
            subtitle: AppText(S.of(context).paymentLegend),
            value: _showPaymentLegend,
            onChanged: (v) {
              _updateState(() => _showPaymentLegend = v);
              _saveSetting('show_payment_legend', v ? 1 : 0);
            },
          ),

          // Payment Legend Text Field (visible if toggle on)
          if (_showPaymentLegend)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _paymentLegendController,
                decoration: InputDecoration(
                  hintText: S.of(context).legendHint,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check, color: AppColors.success),
                    onPressed: () => _saveSetting(
                      'payment_legend',
                      _paymentLegendController.text.trim(),
                    ),
                  ),
                ),
                onSubmitted: (v) => _saveSetting('payment_legend', v.trim()),
              ),
            ),
        ],
      ),
    );
  }
}
