import 'package:flutter/material.dart';
import 'package:vaultflow/core/theme/app_theme.dart';

class AppErrorWidget extends StatefulWidget {
  final String title;
  final String message;
  final String? technicalDetails;
  final String actionLabel;
  final VoidCallback? onRetry;

  const AppErrorWidget({
    super.key,
    this.title = 'System Anomaly Detected',
    required this.message,
    this.technicalDetails,
    this.actionLabel = 'System Reboot & Retry',
    this.onRetry,
  });

  @override
  State<AppErrorWidget> createState() => _AppErrorWidgetState();
}

class _AppErrorWidgetState extends State<AppErrorWidget> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.expense.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.expense.withOpacity(0.08),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Glowing Neon Error Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.elevatedCardBg,
                  border: Border.all(color: AppTheme.expense.withOpacity(0.5)),
                  boxShadow: AppTheme.premiumGlow(AppTheme.expense, opacity: 0.15, radius: 15),
                ),
                child: const Icon(
                  Icons.report_problem_rounded,
                  color: AppTheme.expense,
                  size: 38,
                ),
              ),
              const SizedBox(height: 24),
              // Error Title
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Friendly Message
              Text(
                widget.message,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              // Technical details expansion if available
              if (widget.technicalDetails != null && widget.technicalDetails!.isNotEmpty) ...[
                const SizedBox(height: 16),
                InkWell(
                  onTap: () {
                    setState(() {
                      _showDetails = !_showDetails;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _showDetails ? 'Hide Diagnostics' : 'Show Diagnostics',
                          style: TextStyle(
                            color: AppTheme.textSecondary.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          _showDetails ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          color: AppTheme.textSecondary.withOpacity(0.7),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showDetails) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 150),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: SelectableText(
                        widget.technicalDetails!,
                        style: const TextStyle(
                          color: AppTheme.expense,
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
              
              if (widget.onRetry != null) ...[
                const SizedBox(height: 24),
                // Action/Retry Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: widget.onRetry,
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: AppTheme.expenseGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppTheme.premiumGlow(AppTheme.expense, opacity: 0.25, radius: 10),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh_rounded, color: AppTheme.textPrimary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            widget.actionLabel,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
