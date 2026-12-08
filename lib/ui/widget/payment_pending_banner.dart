import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/l10n/app_localizations.dart';

/// PaymentPendingBanner — banner status pembayaran pending sesuai Design
/// System v1.1: countdown dinamis HH:MM:SS + aksi lanjut bayar.
///
/// Sumber waktu: `expiresAt` dari backend. Tidak ada perhitungan nominal
/// di client — banner hanya menampilkan sisa waktu.
class PaymentPendingBanner extends StatefulWidget {
  final DateTime? expiresAt;

  const PaymentPendingBanner({super.key, this.expiresAt});

  @override
  State<PaymentPendingBanner> createState() => _PaymentPendingBannerState();
}

class _PaymentPendingBannerState extends State<PaymentPendingBanner> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expiresAt = widget.expiresAt;

    if (expiresAt == null) {
      return const SizedBox.shrink();
    }

    final remaining = expiresAt.difference(DateTime.now());
    final expired = remaining.isNegative;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingLg,
        vertical: AppTheme.spacingMd,
      ),
      decoration: BoxDecoration(
        color: expired
            ? AppTheme.errorContainer
            : AppTheme.warningContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: expired ? AppTheme.error : AppTheme.accentColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            expired ? Icons.error_outline : Icons.timer_outlined,
            size: 20,
            color: expired ? AppTheme.error : AppTheme.accentColor,
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Text(
              expired
                  ? l10n.fun_paymentExpired
                  : l10n.fun_payWithin(_format(remaining)),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: expired ? AppTheme.onErrorContainer : AppTheme.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
