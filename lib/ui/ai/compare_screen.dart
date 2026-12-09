import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/repo/compare_repository.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:sasacation/utils/money.dart';

/// F.3 AI Hotel Compare — layar hasil perbandingan 2–3 hotel.
/// Dibuka dengan `extra`: daftar ID hotel (dari wishlist/search).
/// Fail-soft: error BE → pesan + tombol kembali (no-fake-data).
class CompareScreen extends StatefulWidget {
  final List<String> hotelIds;
  const CompareScreen({super.key, required this.hotelIds});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late final Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = CompareRepository().compare(widget.hotelIds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bandingkan Hotel'), centerTitle: true),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(AppTheme.spacingGutter),
              child: SasaShimmerList(itemCount: 4),
            );
          }
          if (snap.hasError || !snap.hasData) {
            return SasaErrorStateView(
              title: 'Gagal membandingkan hotel',
              message: '${snap.error ?? 'Coba lagi dalam beberapa saat.'}',
              retryLabel: 'Kembali',
              onRetry: () => context.pop(),
            );
          }
          final data = snap.data!;
          final matrix = List<Map<String, dynamic>>.from(
            (data['matrix'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
          final tradeoffs = List<String>.from(data['tradeoffs'] ?? []);
          if (matrix.isEmpty) {
            return const SasaEmptyStateView(
              title: 'Belum ada data perbandingan',
              message: 'Pilih minimal dua hotel untuk dibandingkan.',
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingGutter),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingLg),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTint,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.auto_awesome, size: 20, color: AppTheme.primary),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Text('${data['verdict'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              Text('Perbandingan', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTheme.spacingSm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    const DataColumn(label: Text('Aspek')),
                    for (final m in matrix) DataColumn(label: Text('${m['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: [
                    _row('Harga', matrix, (m) {
                      final p = (m['price'] as num?)?.toDouble();
                      if (p == null || p <= 0) {
                        return const Text('Belum tersedia',
                            style: TextStyle(fontSize: 11, color: AppTheme.textTertiary));
                      }
                      return MoneyText(p);
                    }),
                    _row('Lokasi', matrix, (m) => _stars(m['locationScore'])),
                    _row('Kamar', matrix, (m) => _stars(m['roomScore'])),
                    _row('Sarapan', matrix, (m) => _yesNo(m['breakfast'] == true)),
                    _row('Kolam', matrix, (m) => _yesNo(m['pool'] == true)),
                    _row('Couple', matrix, (m) => _stars(m['coupleFit'])),
                    _row('Nilai', matrix, (m) => Text('${m['value'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              Text('Trade-offs', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTheme.spacingSm),
              ...tradeoffs.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.remove, size: 16, color: AppTheme.textTertiary),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(child: Text(t, style: Theme.of(context).textTheme.bodyMedium)),
                    ]),
                  )),
              const SizedBox(height: AppTheme.spacingLg),
              Row(children: [
                for (int i = 0; i < matrix.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push(AppRouter.hotelDetailPath('${matrix[i]['hotelId']}')),
                      child: Text('${matrix[i]['name'] ?? 'Detail'}', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ]),
            ]),
          );
        },
      ),
    );
  }

  DataRow _row(String label, List<Map<String, dynamic>> matrix, Widget Function(Map<String, dynamic>) cell) {
    return DataRow(cells: [DataCell(Text(label)), for (final m in matrix) DataCell(cell(m))]);
  }

  Widget _stars(dynamic v) {
    final n = (v is num) ? v.toInt() : null;
    if (n == null || n <= 0) {
      return const Text(
        'Belum tersedia',
        style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        n.clamp(1, 5),
        (_) => const Icon(Icons.star_rounded, size: 14, color: AppTheme.ratingColor),
      ),
    );
  }

  Widget _yesNo(bool value) => Icon(
        value ? Icons.check_circle_rounded : Icons.cancel_outlined,
        size: 18,
        color: value ? AppTheme.successText : AppTheme.textTertiary,
      );
}
