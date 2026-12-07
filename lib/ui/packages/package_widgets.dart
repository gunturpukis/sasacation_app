import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/l10n/app_localizations.dart';

/// Label status booking paket dari server. Status tak dikenal ditampilkan
/// apa adanya (capitalized) agar tidak menyesatkan.
String packageStatusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case 'pending':
      return l10n.pkg_statusPending;
    case 'confirmed':
      return l10n.pkg_statusConfirmed;
    case 'cancelled':
      return l10n.pkg_statusCancelled;
    case 'expired':
      return l10n.pkg_statusExpired;
    case 'completed':
      return l10n.pkg_statusCompleted;
    default:
      if (status.isEmpty) return status;
      return status[0].toUpperCase() + status.substring(1);
  }
}

Color packageStatusColor(String status) {
  switch (status) {
    case 'pending':
      return AppTheme.secondaryContainer;
    case 'confirmed':
      return AppTheme.successColor;
    case 'cancelled':
      return AppTheme.error;
    case 'expired':
      return AppTheme.outline;
    case 'completed':
      return AppTheme.primaryContainer;
    default:
      return AppTheme.outline;
  }
}

/// Label status attempt pembayaran (Midtrans) — berbeda dari status booking.
String packagePaymentStatusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case 'pending':
      return l10n.pkg_statusPending;
    case 'settlement':
    case 'capture':
      return l10n.pkg_payStatusPaid;
    case 'deny':
    case 'cancel':
    case 'failure':
      return l10n.pkg_payStatusFailed;
    case 'expire':
      return l10n.pkg_statusExpired;
    case 'refund':
    case 'partial_refund':
      return l10n.pkg_payStatusRefunded;
    default:
      if (status.isEmpty) return status;
      return status[0].toUpperCase() + status.substring(1);
  }
}

Color packagePaymentStatusColor(String status) {
  switch (status) {
    case 'settlement':
    case 'capture':
      return AppTheme.successColor;
    case 'deny':
    case 'cancel':
    case 'failure':
      return AppTheme.error;
    case 'expire':
      return AppTheme.outline;
    case 'refund':
    case 'partial_refund':
      return AppTheme.secondary;
    default:
      return AppTheme.secondaryContainer;
  }
}

class PackageStatusBadge extends StatelessWidget {
  final String status;
  const PackageStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = packageStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        packageStatusLabel(l10n, status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Label status trip operations (read-only untuk traveler).
String packageTripStatusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case 'planning':
      return l10n.pkg_tripPlanning;
    case 'ready':
      return l10n.pkg_tripReady;
    case 'in_progress':
      return l10n.pkg_tripInProgress;
    case 'completed':
      return l10n.pkg_tripCompleted;
    case 'cancelled':
      return l10n.pkg_tripCancelled;
    default:
      if (status.isEmpty) return status;
      return status[0].toUpperCase() + status.substring(1);
  }
}

Color packageTripStatusColor(String status) {
  switch (status) {
    case 'planning':
      return AppTheme.secondaryContainer;
    case 'ready':
      return AppTheme.successColor;
    case 'in_progress':
      return AppTheme.primaryContainer;
    case 'completed':
      return AppTheme.outline;
    case 'cancelled':
      return AppTheme.error;
    default:
      return AppTheme.outline;
  }
}

class PackageTripBadge extends StatelessWidget {
  final String status;
  const PackageTripBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = packageTripStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        packageTripStatusLabel(l10n, status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Gambar cover paket. `storage_key` bisa berupa URL penuh; bila bukan URL
/// (mis. key storage tanpa endpoint publik) tampilkan placeholder jujur.
class PackageCover extends StatelessWidget {
  final String? url;
  final double height;
  final BorderRadius? borderRadius;
  const PackageCover({
    super.key,
    required this.url,
    this.height = 160,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppTheme.radiusCard);
    final isHttp = url != null &&
        (url!.startsWith('http://') || url!.startsWith('https://'));
    if (!isHttp) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryContainer, AppTheme.tertiaryContainer],
            ),
          ),
          child: const Icon(
            Icons.landscape_outlined,
            size: 44,
            color: Colors.white70,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url!,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ClipRRect(
          borderRadius: radius,
          child: Container(
            height: height,
            color: AppTheme.surfaceContainerHigh,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: AppTheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}

String formatPackageDate(DateTime? date) =>
    date == null ? '-' : DateFormat('dd MMM yyyy').format(date.toLocal());

String formatPackageDateRange(DateTime? from, DateTime? to) {
  if (from == null) return '-';
  if (to == null ||
      DateFormat('yyyyMMdd').format(from) ==
          DateFormat('yyyyMMdd').format(to)) {
    return formatPackageDate(from);
  }
  return '${formatPackageDate(from)} - ${formatPackageDate(to)}';
}

/// Harga paket dari backend adalah IDR eksplisit (bukan USD seperti hotel),
/// jadi JANGAN pakai [MoneyText]/kurs forex. Tampilkan nilai server apa adanya.
String formatPackageMoney(double amount, {String currency = 'IDR'}) {
  if (currency == 'IDR') {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }
  return NumberFormat.currency(
    locale: 'en_US',
    name: currency,
    decimalDigits: 0,
  ).format(amount);
}
