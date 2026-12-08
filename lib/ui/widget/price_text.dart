import 'package:flutter/material.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/utils/money.dart';

/// PriceText — satu-satunya jalur render nominal uang sesuai Design System
/// v1.1. Format: `Rp 1.250.000 /malam`.
///
/// - Nominal memakai warna `accent` (#AB3500), weight SemiBold (w600).
/// - Satuan memakai warna `text-tertiary` (#5A6565), ukuran `caption`.
/// - Tetap mengikuti kurs live lewat [MoneyText].
class PriceText extends StatelessWidget {
  /// Harga dalam USD (kontrak backend). Konversi Rp dilakukan [MoneyText].
  final double usd;

  /// Satuan di belakang harga, mis. `malam`, `orang`, `paket`.
  /// Kosongkan bila tidak ada satuan.
  final String unit;

  /// Override kurs per-sumber (mis. `pricing.fx` di checkout).
  final double? rate;

  /// Ukuran besar (mis. hero card) memakai `title`; default `body-strong`.
  final bool large;

  /// Tampilkan "(estimasi)" saat mode Rp aktif.
  final bool estimate;

  final TextStyle? numberStyle;
  final TextStyle? unitStyle;

  const PriceText(
    this.usd, {
    super.key,
    this.unit = '',
    this.rate,
    this.large = false,
    this.estimate = false,
    this.numberStyle,
    this.unitStyle,
  });

  @override
  Widget build(BuildContext context) {
    final baseNumber = large
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyMedium;
    final nominal = (numberStyle ??
            baseNumber?.copyWith(
              color: AppTheme.accentColor,
              fontWeight: FontWeight.w600,
            )) ??
        const TextStyle(
          color: AppTheme.accentColor,
          fontWeight: FontWeight.w600,
        );

    final satuan = unitStyle ??
        const TextStyle(
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w400,
          color: AppTheme.textTertiary,
        );

    return MoneyText(
      usd,
      rate: rate,
      style: nominal,
      suffix: unit.isEmpty ? '' : ' /$unit',
      suffixStyle: satuan,
      estimateSuffix: estimate ? ' (estimasi)' : '',
    );
  }
}
