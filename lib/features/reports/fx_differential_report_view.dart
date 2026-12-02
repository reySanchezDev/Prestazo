part of 'fx_differential_report_screen.dart';

/// Main view for the FX differential report.
extension _FxDifferentialReportView on _FxDifferentialReportScreenState {
  Widget _buildFxReportView(BuildContext context) {
    _localeName = Localizations.localeOf(context).toString();
    return Column(
      children: [
        // Report Header with title and actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  S.of(context).fxDifferentialReport,
                  style: AppTypography.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: _isGeneratingPdf
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share),
                tooltip: S.of(context).sharePdf,
                onPressed: _isGeneratingPdf ? null : _generateAndSharePdf,
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: S.of(context).refresh,
                onPressed: _loadData,
              ),
            ],
          ),
        ),

        // Date Range Selector
        _buildDateRangeSelector(),

        // Summary Cards
        _buildSummaryCards(),

        // Detail List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _fxPayments.isEmpty
              ? _buildEmptyState()
              : _buildDetailList(),
        ),
      ],
    );
  }
}
