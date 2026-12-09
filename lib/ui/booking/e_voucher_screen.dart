import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/package_model.dart';
import 'package:sasacation/ui/packages/package_widgets.dart';
import 'package:sasacation/ui/widget/payment_pending_banner.dart';

/// E-Voucher & Tiket Resmi untuk booking paket traveler.
///
/// Seluruh isi dirender dari [PackageBookingDetail] (sumber kebenaran backend).
/// Tidak ada data karangan: bila field tidak tersedia, bagian terkait
/// disembunyikan. Voucher berstatus lunas hanya bila booking `confirmed`
/// atau ada attempt pembayaran `settlement`/`capture`.
class EVoucherScreen extends StatelessWidget {
  final PackageBookingDetail detail;

  const EVoucherScreen({super.key, required this.detail});

  PackagePaymentAttempt? get _paidAttempt {
    for (final attempt in detail.payments) {
      if (attempt.status == 'settlement' || attempt.status == 'capture') {
        return attempt;
      }
    }
    return null;
  }

  bool get _isPaid =>
      detail.booking.status == 'confirmed' || _paidAttempt != null;

  @override
  Widget build(BuildContext context) {
    final booking = detail.booking;
    final paidAttempt = _paidAttempt;
    final paidAt = paidAttempt?.paidAt;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('E Voucher & Tiket Resmi'),
        actions: [
          IconButton(
            tooltip: 'Salin kode booking',
            icon: const Icon(Icons.copy_rounded),
            onPressed: booking.bookingCode.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: booking.bookingCode),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kode booking disalin')),
                      );
                    }
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingGutter,
          AppTheme.spacingMd,
          AppTheme.spacingGutter,
          AppTheme.spacingXxl,
        ),
        children: [
          _CelebrationBanner(
            isPaid: _isPaid,
            provider: paidAttempt?.provider,
            paidAt: paidAt,
            bookingCode: booking.bookingCode,
          ),
          if (!_isPaid && booking.status == 'pending') ...[
            const SizedBox(height: AppTheme.spacingMd),
            PaymentPendingBanner(expiresAt: booking.expiresAt),
          ],
          const SizedBox(height: AppTheme.spacingLg),
          _TicketStub(detail: detail, isPaid: _isPaid),
          if (detail.participants.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingXl),
            _ParticipantsSection(participants: detail.participants),
          ],
          if (detail.participants.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingXl),
            _ManifestSection(participants: detail.participants),
          ],
          const SizedBox(height: AppTheme.spacingXl),
          _DepartureSection(detail: detail),
        ],
      ),
    );
  }
}

class _CelebrationBanner extends StatelessWidget {
  final bool isPaid;
  final String? provider;
  final DateTime? paidAt;
  final String bookingCode;

  const _CelebrationBanner({
    required this.isPaid,
    required this.provider,
    required this.paidAt,
    required this.bookingCode,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isPaid ? AppTheme.successContainer : AppTheme.warningContainer;
    final fg = isPaid ? AppTheme.successText : AppTheme.secondary;
    final icon = isPaid ? Icons.check_circle : Icons.hourglass_top_rounded;
    final title = isPaid ? 'Pembayaran Sukses' : 'Menunggu Pembayaran';

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPaid ? AppTheme.successColor : AppTheme.secondary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.onPrimary, size: 22),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: fg,
                        fontSize: 14,
                      ),
                    ),
                    if (provider != null && provider!.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        '• ${provider!.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isPaid
                      ? 'Kursi dan kabin resmi terkonfirmasi untuk perjalanan Anda.'
                      : 'Selesaikan pembayaran untuk mengaktifkan tiket resmi.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (paidAt != null)
                      DateFormat('dd MMM yyyy, HH:mm')
                          .format(paidAt!.toLocal()),
                    if (bookingCode.isNotEmpty) 'Ref: $bookingCode',
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketStub extends StatelessWidget {
  final PackageBookingDetail detail;
  final bool isPaid;

  const _TicketStub({required this.detail, required this.isPaid});

  @override
  Widget build(BuildContext context) {
    final booking = detail.booking;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.softCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primary, AppTheme.primaryContainer],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radius8),
                      ),
                      child: const Icon(
                        Icons.sailing,
                        color: AppTheme.primaryTint,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: Text(
                        booking.packageTitle ?? 'Paket Perjalanan',
                        style: const TextStyle(
                          color: AppTheme.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _StatusChip(isPaid: isPaid),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingLg),
                Text(
                  'Kode Pemesanan (PNR)',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.onPrimary.withValues(alpha: 0.75),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.bookingCode.isEmpty ? '-' : booking.bookingCode,
                  style: const TextStyle(
                    color: AppTheme.primaryTint,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 18, color: AppTheme.primary),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: Text(
                        booking.destination ?? 'Destinasi',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingSm),
                _kv('Tanggal', formatPackageDateRange(
                    booking.departureAt, booking.returnAt)),
                _kv('Peserta', '${booking.participantCount} orang'),
                _kv('Total', formatPackageMoney(booking.total,
                    currency: booking.currency)),
                const SizedBox(height: AppTheme.spacingMd),
                _Perforation(),
                const SizedBox(height: AppTheme.spacingMd),
                Text(
                  'KODE TIKET',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: AppTheme.textTertiary,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingLg,
                    vertical: AppTheme.spacingMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: AppTheme.outlineVariant),
                  ),
                  child: Text(
                    booking.bookingCode.isEmpty ? '-' : booking.bookingCode,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Text(
                  'Tunjukkan kode ini kepada Tour Leader & petugas di dermaga '
                  'sebelum naik ke tender boat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppTheme.textTertiary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isPaid;

  const _StatusChip({required this.isPaid});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? AppTheme.cta : Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text(
        isPaid ? 'LUNAS' : 'PENDING',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: isPaid ? AppTheme.onCta : AppTheme.onPrimary,
        ),
      ),
    );
  }
}

class _Perforation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        24,
        (index) => Expanded(
          child: Container(
            height: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            color: AppTheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}

class _ParticipantsSection extends StatelessWidget {
  final List<BookingParticipant> participants;

  const _ParticipantsSection({required this.participants});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Alokasi Peserta',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${participants.length} Peserta',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingSm),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppTheme.spacingMd,
          crossAxisSpacing: AppTheme.spacingMd,
          childAspectRatio: 1.9,
          children: [
            for (var i = 0; i < participants.length; i++)
              _ParticipantCard(index: i, participant: participants[i]),
          ],
        ),
      ],
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  final int index;
  final BookingParticipant participant;

  const _ParticipantCard({required this.index, required this.participant});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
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
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.primaryTint,
                  borderRadius: BorderRadius.circular(AppTheme.radius8),
                ),
                child: Text(
                  '${index + 1}'.padLeft(2, '0'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            participant.fullName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          if (participant.identityNumber != null &&
              participant.identityNumber!.isNotEmpty)
            Text(
              'ID: ${_maskId(participant.identityNumber)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textTertiary,
              ),
            ),
        ],
      ),
    );
  }
}

class _ManifestSection extends StatelessWidget {
  final List<BookingParticipant> participants;

  const _ManifestSection({required this.participants});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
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
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user,
                    size: 18, color: AppTheme.primary),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              const Expanded(
                child: Text(
                  'Manifest Peserta',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${participants.length} terdaftar',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.successText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          for (var i = 0; i < participants.length; i++) ...[
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${participants[i].fullName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        if (participants[i].identityNumber != null &&
                            participants[i].identityNumber!.isNotEmpty)
                          Text(
                            'ID: ${_maskId(participants[i].identityNumber)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textTertiary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.check,
                      size: 18, color: AppTheme.successText),
                ],
              ),
            ),
            if (i != participants.length - 1)
              const SizedBox(height: AppTheme.spacingSm),
          ],
        ],
      ),
    );
  }
}

class _DepartureSection extends StatelessWidget {
  final PackageBookingDetail detail;

  const _DepartureSection({required this.detail});

  @override
  Widget build(BuildContext context) {
    final booking = detail.booking;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jadwal & Keberangkatan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(Icons.event_available,
                    size: 22, color: AppTheme.primary),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatPackageDateRange(
                          booking.departureAt, booking.returnAt),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (booking.destination != null)
                      Text(
                        booking.destination!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: AppTheme.primaryTint,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: const Text(
              'Detail titik kumpul, tour leader, dan manifest KSOP mengikuti '
              'informasi resmi dari operator. Periksa kembali sebelum hari '
              'keberangkatan.',
              style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

String _maskId(String? value) {
  if (value == null || value.isEmpty) return '-';
  final clean = value.replaceAll(RegExp(r'\s'), '');
  if (clean.length <= 4) return '••••';
  return '••••${clean.substring(clean.length - 4)}';
}
