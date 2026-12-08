import 'package:flutter/material.dart';
import 'package:sasacation/core/apptheme.dart';

/// SasaEmptyStateView — state kosong universal (v1.1): ikon, judul, penjelasan,
/// dan satu aksi pemandu. Jangan tampilkan data dummy.
class SasaEmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SasaEmptyStateView({
    super.key,
    this.icon = Icons.travel_explore_outlined,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppTheme.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppTheme.primary),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
            if (message != null) ...[
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppTheme.spacingLg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// SasaErrorStateView — state error & retry (v1.1): pesan manusiawi + tombol
/// "Coba lagi". Bedakan pesan koneksi vs server lewat [message].
class SasaErrorStateView extends StatelessWidget {
  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;

  const SasaErrorStateView({
    super.key,
    this.title = 'Gagal memuat data',
    this.message,
    this.retryLabel = 'Coba lagi',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppTheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off_outlined, size: 48, color: AppTheme.error),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
            if (message != null) ...[
              const SizedBox(height: AppTheme.spacingSm),
              Text(message!, textAlign: TextAlign.center, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppTheme.spacingLg),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 20),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// SasaOfflineBanner — banner peringatan mode offline di bagian atas konten.
class SasaOfflineBanner extends StatelessWidget {
  final String label;

  const SasaOfflineBanner({super.key, this.label = 'Mode Offline Aktif'});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.warningContainer,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingGutter,
        vertical: AppTheme.spacingMd,
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 20, color: AppTheme.accentColor),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
