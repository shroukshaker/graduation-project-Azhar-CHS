import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../network/api_client.dart';
import '../theme/app_colors.dart';

class ErrorDialog extends StatelessWidget {
  final ApiException error;
  final VoidCallback? onRetry;
  final VoidCallback? onPrimaryAction;

  const ErrorDialog({
    super.key,
    required this.error,
    this.onRetry,
    this.onPrimaryAction,
  });

  static void show(
    BuildContext context, {
    required ApiException error,
    VoidCallback? onRetry,
    VoidCallback? onPrimaryAction,
  }) {
    showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        error: error,
        onRetry: onRetry,
        onPrimaryAction: onPrimaryAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = Localizations.localeOf(context).languageCode;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          // use app card color in light mode, keep dark card in dark mode
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon circle
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.error_outline,
                  color: AppColors.warning,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              l10n == 'ar' ? 'تنبيه التسجيل' : 'REGISTRATION ALERT',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.primaryDark,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n == 'ar'
                  ? 'النظام اكتشف تسجيلًا موجودًا.'
                  : 'System detected an existing enrollment.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppColors.textGrey600,
              ),
            ),
            const SizedBox(height: 12),

            // Main message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                error.message,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : AppColors.primaryDark,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onPrimaryAction != null) onPrimaryAction!();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      l10n == 'ar' ? 'عرض جدولي' : 'View My Schedule',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n == 'ar' ? 'إغلاق' : 'Dismiss',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : AppColors.textGrey600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: isDark ? Colors.white70 : AppColors.textGrey600,
            ),
          ),
        ),
      ],
    );
  }

  String? _extractTxn(Map<String, dynamic>? data) {
    if (data == null) return null;
    final keys = [
      'transaction_id',
      'transactionId',
      'txn',
      'tx',
      'tx_id',
      'txid',
    ];
    for (final key in keys) {
      if (data.containsKey(key) && data[key] != null)
        return data[key].toString();
    }

    // Try common nested locations
    if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
      return _extractTxn(data['data'] as Map<String, dynamic>);
    }

    return null;
  }

  String _formatJson(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    _formatJsonRecursive(data, buffer, 0);
    return buffer.toString();
  }

  void _formatJsonRecursive(dynamic data, StringBuffer buffer, int indent) {
    final spaces = '  ' * indent;

    if (data is Map<String, dynamic>) {
      buffer.writeln('{');
      data.forEach((key, value) {
        buffer.write('$spaces  "$key": ');
        _formatJsonRecursive(value, buffer, indent + 1);
        buffer.writeln(',');
      });
      buffer.write('$spaces}');
    } else if (data is List) {
      buffer.writeln('[');
      for (var item in data) {
        buffer.write('$spaces  ');
        _formatJsonRecursive(item, buffer, indent + 1);
        buffer.writeln(',');
      }
      buffer.write('$spaces]');
    } else if (data is String) {
      buffer.write('"$data"');
    } else if (data is num || data is bool) {
      buffer.write(data.toString());
    } else if (data == null) {
      buffer.write('null');
    } else {
      buffer.write('"${data.toString()}"');
    }
  }
}
