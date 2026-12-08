import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sasacation/core/apptheme.dart';

/// SasaShimmer — loading skeleton sesuai Design System v1.1: gradien pulsa
/// lembut dari `surface-container` ke `surface-container-high`, tanpa
/// circular spinner satu layar penuh.
class SasaShimmer extends StatelessWidget {
  final Widget child;

  const SasaShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceContainer,
      highlightColor: AppTheme.surfaceContainerHigh,
      child: child,
    );
  }
}

/// Kotak skeleton dengan radius token.
class SasaShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const SasaShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppTheme.radiusLg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Kartu skeleton siap pakai (butuh [SasaShimmer] sebagai pembungkus animasi).
class SasaShimmerCard extends StatelessWidget {
  final double height;
  final double borderRadius;

  const SasaShimmerCard({
    super.key,
    this.height = 160,
    this.borderRadius = AppTheme.radiusCard,
  });

  @override
  Widget build(BuildContext context) {
    return SasaShimmer(
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Daftar baris skeleton untuk ListRow / hasil pencarian.
class SasaShimmerList extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const SasaShimmerList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 76,
  });

  @override
  Widget build(BuildContext context) {
    return SasaShimmer(
      child: Column(
        children: List.generate(
          itemCount,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spacingMd),
            child: SasaShimmerBox(height: itemHeight, borderRadius: AppTheme.radiusLg),
          ),
        ),
      ),
    );
  }
}
