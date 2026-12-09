import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/package_model.dart';
import 'package:sasacation/data/repo/package_repository.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/ui/packages/package_widgets.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';

class PackageBookingsScreen extends StatefulWidget {
  const PackageBookingsScreen({super.key});

  @override
  State<PackageBookingsScreen> createState() => _PackageBookingsScreenState();
}

class _PackageBookingsScreenState extends State<PackageBookingsScreen> {
  final PackageRepository _repo = PackageRepository();
  bool _loading = true;
  List<PackageBooking> _bookings = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _repo.getMyBookings();
    if (!mounted) return;
    setState(() {
      _bookings = result.data ?? const [];
      _error = result.message;
      _loading = false;
    });
  }

  Future<void> _cancel(PackageBooking booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.pkg_cancelTitle),
        content: Text(l10n.pkg_cancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(l10n.pkg_cancelAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await _repo.cancelBooking(booking.id);
    if (!mounted) return;
    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pkg_cancelSuccess),
          backgroundColor: AppTheme.successColor,
        ),
      );
      await _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text((result['message'] as String?) ?? l10n.pkg_cancelFailed),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pkg_myTitle)),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(AppTheme.spacingGutter),
              child: SasaShimmerList(),
            )
          : _error != null
              ? SasaErrorStateView(
                  title: 'Gagal memuat booking',
                  message: _error,
                  onRetry: _load,
                )
              : _bookings.isEmpty
              ? _buildEmpty(l10n)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    itemCount: _bookings.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final booking = _bookings[index];
                      return _BookingCard(
                        booking: booking,
                        onTap: () => context
                            .push(AppRouter.packageBookingDetailPath(booking.id))
                            .then((_) => _load()),
                        onCancel: booking.status == 'pending'
                            ? () => _cancel(booking)
                            : null,
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    return SasaEmptyStateView(
      icon: Icons.luggage_outlined,
      title: l10n.pkg_noBookings,
      actionLabel: l10n.pkg_title,
      onAction: () => context.push(AppRouter.packages),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final PackageBooking booking;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const _BookingCard({
    required this.booking,
    required this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: AppTheme.softCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.packageTitle ?? l10n.pkg_title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                PackageStatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.pkg_bookingCodeValue(booking.bookingCode),
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.outline,
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.event, size: 14, color: AppTheme.outline),
                const SizedBox(width: 6),
                Text(
                  formatPackageDateRange(
                      booking.departureAt, booking.returnAt),
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.group_outlined,
                    size: 14, color: AppTheme.outline),
                const SizedBox(width: 6),
                Text(
                  l10n.pkg_participantCount(booking.participantCount),
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.fun_totalLabel,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.outline)),
                    Text(
                      formatPackageMoney(booking.total,
                          currency: booking.currency),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary),
                    ),
                  ],
                ),
                if (onCancel != null)
                  TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                        foregroundColor: AppTheme.error),
                    child: Text(l10n.pkg_cancelAction),
                  )
                else
                  const Icon(Icons.arrow_forward_ios,
                      size: 14, color: AppTheme.outline),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
