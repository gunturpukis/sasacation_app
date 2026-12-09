import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/package_model.dart';
import 'package:sasacation/data/repo/package_repository.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/ui/packages/package_widgets.dart';
import 'package:sasacation/ui/widget/payment_pending_banner.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:url_launcher/url_launcher.dart';

class PackageBookingDetailScreen extends StatefulWidget {
  final String bookingId;
  const PackageBookingDetailScreen({super.key, required this.bookingId});

  @override
  State<PackageBookingDetailScreen> createState() =>
      _PackageBookingDetailScreenState();
}

class _PackageBookingDetailScreenState
    extends State<PackageBookingDetailScreen> with WidgetsBindingObserver {
  final PackageRepository _repo = PackageRepository();
  bool _loading = true;
  bool _cancelling = false;
  bool _paying = false;
  PackageBookingDetail? _detail;
  PackageBookingTrip? _tripInfo;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Setelah kembali dari browser pembayaran, muat ulang status dari server.
    if (state == AppLifecycleState.resumed &&
        !_loading &&
        !_cancelling &&
        !_paying) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _repo.getMyBooking(widget.bookingId);
    final tripResult = await _repo.getBookingTrip(widget.bookingId);
    if (!mounted) return;
    setState(() {
      _detail = result.data;
      _tripInfo = tripResult.data;
      _error = result.message;
      _loading = false;
    });
  }

  Future<void> _cancel() async {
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
    setState(() => _cancelling = true);
    final result = await _repo.cancelBooking(widget.bookingId);
    if (!mounted) return;
    setState(() => _cancelling = false);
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

  Future<void> _pay() async {
    if (_paying) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _paying = true);
    final result = await _repo.createPaymentIntent(widget.bookingId);
    if (!mounted) return;
    setState(() => _paying = false);

    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((result['message'] as String?) ?? l10n.pkg_payFailed),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final attempt = result['attempt'] as PackagePaymentAttempt?;
    final redirectUrl = attempt?.redirectUrl;
    if (redirectUrl == null || redirectUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pkg_payFailed),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final opened = await launchUrl(
      Uri.parse(redirectUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pkg_payLaunchFailed),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }
    // Redirect bukan bukti lunas: status hanya berubah lewat webhook server.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.pkg_payAfterLaunch)),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pkg_myTitle)),
      body: _loading
          ? const Center(
              child: SasaShimmerCard(height: 220),
            )
          : detail == null
              ? SasaErrorStateView(
                  title: _error ?? l10n.pkg_notFound,
                  message: _error != null
                      ? null
                      : 'Booking tidak ditemukan atau tidak dapat diakses.',
                  onRetry: _load,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    children: [
                      _buildHeader(context, l10n, detail),
                      if (_tripInfo?.trip != null) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(l10n.pkg_tripStatusTitle),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: PackageTripBadge(
                            status: _tripInfo!.trip!.status,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildMoney(context, l10n, detail.booking),
                      if (detail.booking.status == 'confirmed') ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                context.push(AppRouter.eVoucher, extra: detail),
                            icon: const Icon(Icons.qr_code_2_rounded),
                            label: const Text('Lihat E-Voucher & Tiket'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _SectionTitle(l10n.pkg_participantsTitle),
                      const SizedBox(height: 8),
                      ...detail.participants.asMap().entries.map(
                            (entry) => _participantTile(entry.key, entry.value),
                          ),
                      if (detail.history.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(l10n.pkg_historyTitle),
                        const SizedBox(height: 8),
                        ...detail.history.map(_historyLine),
                      ],
                      const SizedBox(height: 16),
                      if (detail.payments.isNotEmpty) ...[
                        _paymentStatusContainer(
                            context, l10n, detail.payments.first),
                        const SizedBox(height: 16),
                      ],
                      if (detail.booking.status == 'pending') ...[
                        PaymentPendingBanner(
                          expiresAt: detail.booking.expiresAt,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _paying ? null : _pay,
                            icon: _paying
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppTheme.onPrimary),
                                  )
                                : const Icon(Icons.lock_outline),
                            label: Text(l10n.pkg_payNow),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _cancelling ? null : _cancel,
                            icon: _cancelling
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.cancel_outlined),
                            label: Text(l10n.pkg_cancelAction),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.error,
                              side: const BorderSide(color: AppTheme.error),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(
      BuildContext context, AppLocalizations l10n, PackageBookingDetail detail) {
    final booking = detail.booking;
    return Container(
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
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              PackageStatusBadge(status: booking.status),
            ],
          ),
          if (booking.destination != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppTheme.outline),
                const SizedBox(width: 4),
                Text(booking.destination!,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.outline)),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event, size: 14, color: AppTheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  formatPackageDateRange(
                      booking.departureAt, booking.returnAt),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.confirmation_number_outlined,
                  size: 14, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                l10n.pkg_bookingCodeValue(booking.bookingCode),
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          if (booking.status == 'pending' && booking.expiresAt != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.timer_outlined,
                    size: 14, color: AppTheme.secondary),
                const SizedBox(width: 6),
                Text(
                  l10n.pkg_expiresAt(DateFormat('dd MMM yyyy HH:mm')
                      .format(booking.expiresAt!.toLocal())),
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentStatusContainer(
    BuildContext context,
    AppLocalizations l10n,
    PackagePaymentAttempt attempt,
  ) {
    final color = packagePaymentStatusColor(attempt.status);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.pkg_paymentStatus,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.onSurfaceVariant),
            ),
          ),
          Text(
            packagePaymentStatusLabel(l10n, attempt.status),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildMoney(
      BuildContext context, AppLocalizations l10n, PackageBooking booking) {
    Widget row(String label, double amount, {bool bold = false}) {
      final style = TextStyle(
        fontSize: bold ? 16 : 13,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: bold ? AppTheme.accentColor : AppTheme.onSurfaceVariant,
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            Text(
              formatPackageMoney(amount, currency: booking.currency),
              style: style,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        children: [
          row(l10n.pkg_subtotal, booking.subtotal),
          if (booking.discount > 0) row(l10n.pkg_discount, -booking.discount),
          if (booking.tax > 0) row(l10n.pkg_tax, booking.tax),
          const Divider(),
          row(l10n.fun_totalLabel, booking.total, bold: true),
        ],
      ),
    );
  }

  Widget _participantTile(int index, BookingParticipant participant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(participant.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (participant.email != null)
                  Text(participant.email!,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.outline)),
                if (participant.phone != null)
                  Text(participant.phone!,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.outline)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyLine(dynamic raw) {
    final map = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    final status = '${map['to_status'] ?? map['status'] ?? ''}';
    final createdAt = DateTime.tryParse('${map['created_at'] ?? ''}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppTheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              status.isEmpty
                  ? '-'
                  : packageStatusLabel(AppLocalizations.of(context), status),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          if (createdAt != null)
            Text(
              DateFormat('dd MMM yyyy HH:mm').format(createdAt.toLocal()),
              style:
                  const TextStyle(fontSize: 11, color: AppTheme.outline),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}
