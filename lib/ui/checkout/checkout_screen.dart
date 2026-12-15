
import 'package:flutter/material.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/checkout_model.dart';
import 'package:sasacation/data/model/hotel_model.dart';
import 'package:sasacation/data/repo/checkout_repository.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/utils/money.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:sasacation/viewmodel/checkout/checkout_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
 
/// View: CheckoutScreen
/// FIX: menggunakan CheckoutBloc dari root MultiBlocProvider (bukan buat baru)
/// Dispatch CheckoutInitiated saat initState.
class CheckoutScreen extends StatefulWidget {
  final HotelModel hotel;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int guestCount;
  final String? notes;
 
  const CheckoutScreen({
    super.key,
    required this.hotel,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.guestCount,
    this.notes,
  });
 
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}
 
/// Step checkout: dipisah agar meniru pola Agoda (Review booking -> Payment)
/// alih-alih menumpuk semua di satu layar. Murni state UI lokal — tidak
/// mengubah CheckoutBloc/backend sama sekali.
enum _CheckoutStep { review, payment }
 
class _CheckoutScreenState extends State<CheckoutScreen> {
  _CheckoutStep _step = _CheckoutStep.review;
  // F4: kartu tersimpan dimuat sekali (read-only di layar ini; rename
  // me-refresh list). Null = belum dimuat; [] = tidak punya kartu.
  List<SavedPaymentMethod>? _savedMethods;
  String? _savedMethodsError;

  @override
  void initState() {
    super.initState();
    // Dispatch ke root CheckoutBloc — tidak buat BlocProvider baru
    context.read<CheckoutBloc>().add(CheckoutInitiated(
      hotelId: widget.hotel.id,
      checkIn: widget.checkIn,
      checkOut: widget.checkOut,
      guestCount: widget.guestCount,
      notes: widget.notes,
    ));
    _loadSavedMethods();
  }

  Future<void> _loadSavedMethods() async {
    final result = await CheckoutRepository().getSavedMethods();
    if (!mounted) return;
    setState(() {
      _savedMethods = result.ok ? result.data : null;
      _savedMethodsError = result.ok ? null : result.message;
    });
  }
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<CheckoutBloc, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutAwaitingPayment) {
          _launchPaymentUrl(context, state.redirectUrl);
        } else if (state is CheckoutPaymentSuccess) {
          context.pushReplacement(AppRouter.bookingConfirm, extra: state.result);
        } else if (state is CheckoutError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.error),
          );
        }
      },
      builder: (context, state) {
        final isPaymentInFlight = state is CheckoutPaymentProcessing || state is CheckoutAwaitingPayment;
        return Scaffold(
          appBar: AppBar(
            title: Text(_step == _CheckoutStep.review ? l10n.fun_reviewBookingTitle : l10n.fun_paymentTitle),
            centerTitle: true,
            // Dikunci selama proses bayar berjalan (termasuk saat polling
            // menunggu webhook Midtrans) — polling jalan di background bloc
            // terlepas dari navigasi, jadi mencegah keluar di tengah proses
            // supaya tidak ada state yang membingungkan/orphan.
            automaticallyImplyLeading: false,
            leading: isPaymentInFlight
                ? null
                : IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      if (_step == _CheckoutStep.payment) {
                        // Kembali ke Review, bukan keluar dari checkout
                        setState(() => _step = _CheckoutStep.review);
                        return;
                      }
                      // Reset checkout state saat back dari Review
                      context.read<CheckoutBloc>().add(CheckoutReset());
                      context.pop();
                    },
                  ),
          ),
          body: Column(
            children: [
              if (state is CheckoutSessionLoaded) _StepIndicator(step: _step),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
          bottomNavigationBar: _buildPayButton(context, state),
        );
      },
    );
  }
 
  Widget _buildBody(BuildContext ctx, CheckoutState state) {
    final l10n = AppLocalizations.of(ctx);
    if (state is CheckoutLoading || state is CheckoutInitial) {
      return const Center(
        child: SasaShimmerCard(height: 220),
      );
    }
    if (state is CheckoutPaymentProcessing) {
      return const Center(
        child: SasaShimmerCard(height: 220),
      );
    }
    if (state is CheckoutAwaitingPayment) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(l10n.fun_waitingPayment, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                l10n.fun_paymentBrowserDesc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => _launchPaymentUrl(ctx, state.redirectUrl),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(l10n.fun_reopenPayment),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primaryContainer),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (state is CheckoutError) {
      return SasaErrorStateView(
        title: state.message,
        onRetry: () => ctx.read<CheckoutBloc>().add(CheckoutInitiated(
              hotelId: widget.hotel.id,
              checkIn: widget.checkIn,
              checkOut: widget.checkOut,
              guestCount: widget.guestCount,
              notes: widget.notes,
            )),
      );
    }
    if (state is CheckoutSessionLoaded) {
      if (_step == _CheckoutStep.review) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HotelSummaryCard(session: state.session),
              const SizedBox(height: 16),
              _StayDetailsCard(
                  checkIn: widget.checkIn,
                  checkOut: widget.checkOut,
                  nights: widget.nights,
                  guestCount: widget.guestCount,
                  notes: widget.notes ?? ''),
              const SizedBox(height: 16),
              _PriceBreakdownCard(pricing: state.session.pricing),
              const SizedBox(height: 16),
              // S2.2: kebijakan reschedule/refund tertulis SEBELUM bayar —
              // syarat kepercayaan domestik (musim liburan = banyak ubah jadwal).
              _PolicyBox(text: l10n.fun_policyReschedule),
              const SizedBox(height: 100),
            ],
          ),
        );
      }
      // Step pembayaran: kartu tersimpan + pilihan metode + toggle save.
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HotelSummaryCard(session: state.session),
            const SizedBox(height: 16),
            if (_savedMethodsError != null) ...[
              SasaErrorStateView(
                title: 'Gagal memuat kartu tersimpan',
                message: _savedMethodsError!,
                onRetry: _loadSavedMethods,
              ),
              const SizedBox(height: 16),
            ]
            else if (_savedMethods != null && _savedMethods!.isNotEmpty) ...[
              _SavedMethodsCard(
                methods: _savedMethods!,
                onRenamed: _loadSavedMethods,
              ),
              const SizedBox(height: 16),
            ],
            _PaymentMethodsCard(
              methods: state.session.paymentMethods,
              selected: state.selectedMethod,
              onSelect: (m) =>
                  ctx.read<CheckoutBloc>().add(CheckoutPaymentMethodSelected(method: m)),
            ),
            // F4: toggle save hanya untuk kartu kredit (kontrak backend).
            if (state.selectedMethod?.id == 'credit_card') ...[
              const SizedBox(height: 12),
              SwitchListTile(
                value: state.saveCard,
                onChanged: (v) => ctx
                    .read<CheckoutBloc>()
                    .add(CheckoutSaveCardChanged(save: v)),
                activeThumbColor: AppTheme.primaryContainer,
                title: Text(
                  l10n.fun_saveCardTitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  l10n.fun_saveCardSubtitle,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
 
  Future<void> _launchPaymentUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fun_failedOpenPayment), backgroundColor: Colors.red),
      );
    }
  }
 
  Widget _buildPayButton(BuildContext ctx, CheckoutState state) {
    final l10n = AppLocalizations.of(ctx);
    if (state is! CheckoutSessionLoaded) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        boxShadow: AppTheme.floatingShadow,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.fun_totalPayment, style: const TextStyle(fontWeight: FontWeight.w500)),
                MoneyText(state.session.pricing.total,
                    rate: state.session.pricing.fxRate,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor),
                    estimateSuffix: l10n.fun_estimateSuffix),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _step == _CheckoutStep.review
                    ? () => setState(() => _step = _CheckoutStep.payment)
                    : (state.canPay
                        ? () => ctx.read<CheckoutBloc>().add(CheckoutPaymentConfirmed())
                        : null),
                style: AppTheme.heroButtonStyle,
                child: Text(
                  _step == _CheckoutStep.review
                      ? l10n.fun_continueToPayment
                      : (state.canPay ? l10n.fun_payNow : l10n.fun_selectPayMethod),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onCta),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
/// Indikator 2 langkah (Review -> Payment) di bagian atas checkout.
class _StepIndicator extends StatelessWidget {
  final _CheckoutStep step;
  const _StepIndicator({required this.step});
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          _StepDot(label: l10n.fun_stepReview, active: true),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: step == _CheckoutStep.payment
                  ? AppTheme.primary
                  : AppTheme.outlineVariant,
            ),
          ),
          _StepDot(label: l10n.fun_stepPayment, active: step == _CheckoutStep.payment),
        ],
      ),
    );
  }
}
 
class _StepDot extends StatelessWidget {
  final String label;
  final bool active;
  const _StepDot({required this.label, required this.active});
 
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppTheme.primary : AppTheme.outlineVariant,
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? AppTheme.primary : AppTheme.outline,
            )),
      ],
    );
  }
}
 
// Sub-widgets
class _HotelSummaryCard extends StatelessWidget {
  final session;
  const _HotelSummaryCard({required this.session});
  @override
  Widget build(BuildContext context) {
    final hotel = session.hotel;
    return _Card(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: Image.network(hotel['image'] ?? '',
                width: 80, height: 70, fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Container(width: 80, height: 70, color: AppTheme.surfaceContainerHigh)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hotel['name'] ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on, size: 13, color: AppTheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(hotel['location'] ?? '',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.onSurfaceVariant)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star, size: 13, color: AppTheme.ratingColor),
                  const SizedBox(width: 4),
                  Text('${hotel['rating']}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 
class _StayDetailsCard extends StatelessWidget {
  final DateTime checkIn, checkOut;
  final int nights, guestCount;
  final String notes;
  const _StayDetailsCard({
    required this.checkIn, required this.checkOut,
    required this.nights, required this.guestCount, required this.notes,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat('EEE, dd MMM yyyy');
    return _Card(
      title: l10n.fun_stayDetailTitle,
      child: Column(
        children: [
          _Row(l10n.fun_checkInLabel, fmt.format(checkIn)),
          _Row(l10n.fun_checkOutLabel, fmt.format(checkOut)),
          _Row(l10n.fun_durationLabel, l10n.fun_nightsCount(nights)),
          _Row(l10n.fun_guestsLabel, l10n.fun_guestCountValue(guestCount)),
          if (notes.isNotEmpty) _Row(l10n.fun_notesLabel, notes),
        ],
      ),
    );
  }
}
 
class _PriceBreakdownCard extends StatelessWidget {
  // Diketik eksplisit (bukan dynamic) agar salah tipe ketahuan saat
  // analyze, bukan saat runtime di tangan user.
  final CheckoutPricing pricing;
  const _PriceBreakdownCard({required this.pricing});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      title: l10n.fun_priceBreakdown,
      child: Column(
        children: [
          _MoneyRow(l10n.fun_pricePerNightRow, pricing.pricePerNight, rate: pricing.fxRate),
          _MoneyRow(l10n.fun_subtotalLabel, pricing.subtotal, rate: pricing.fxRate),
          _MoneyRow(l10n.fun_taxLabel(pricing.taxRate.toStringAsFixed(0)), pricing.tax, rate: pricing.fxRate),
          _MoneyRow(l10n.fun_serviceFeeLabel, pricing.serviceFee, rate: pricing.fxRate),
          // F4: baris cleaning fee hanya bila backend mengirim nilai > 0.
          if (pricing.cleaningFee > 0)
            _MoneyRow(l10n.fun_cleaningFeeLabel, pricing.cleaningFee, rate: pricing.fxRate),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.fun_totalRowLabel, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              MoneyText(pricing.total,
                  rate: pricing.fxRate,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary),
                  estimateSuffix: l10n.fun_estimateSuffix),
            ],
          ),
          const SizedBox(height: 4),
          const _EstimateNote(),
        ],
      ),
    );
  }
}

/// S2.2: kotak kebijakan singkat — user membaca aturan main SEBELUM
/// menekan bayar. Isi dari l10n (ID/EN), bukan hardcode.
class _PolicyBox extends StatelessWidget {
  final String text;
  const _PolicyBox({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined,
              size: 18, color: AppTheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }
}

/// Penjelasan jujur: nominal Rp memakai kurs estimasi — yang ditagih
/// mengikuti hitungan server/Midtrans. Hanya tampil saat mode Rp aktif.
class _EstimateNote extends StatelessWidget {
  const _EstimateNote();
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double?>(
      valueListenable: ForexService.rateListenable,
      builder: (context, rate, _) {
        if (rate == null) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.centerRight,
          child: Text(AppLocalizations.of(context).fun_estimateRateNote,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.outline)),
        );
      },
    );
  }
}

class _MoneyRow extends StatelessWidget {
  final String label;
  final double usd;
  final double? rate;
  const _MoneyRow(this.label, this.usd, {this.rate});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.onSurfaceVariant)),
          MoneyText(usd,
              rate: rate,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
 
class _PaymentMethodsCard extends StatelessWidget {
  final List methods;
  final selected;
  final Function(dynamic) onSelect;
  const _PaymentMethodsCard({required this.methods, required this.selected, required this.onSelect});
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // S2.2: urutan grup mengikuti locale — domisili ID melihat QRIS,
    // e-wallet lokal, dan transfer bank lebih dulu; kartu & PayPal di
    // bawah. Locale lain memakai urutan default (kartu di atas).
    final isId = Localizations.localeOf(context).languageCode == 'id';
    final groups = <String, List>{
      if (isId)
        'QRIS': methods.where((m) => m.id == 'qris').toList(),
      if (!isId)
        l10n.fun_payGroupCard: methods.where((m) => m.id == 'credit_card').toList(),
      l10n.fun_payGroupEWallet: methods.where((m) => ['gopay','ovo','dana'].contains(m.id)).toList(),
      if (isId)
        l10n.fun_payGroupOther: methods.where((m) => m.id == 'bank_transfer').toList(),
      if (!isId)
        l10n.fun_payGroupOther: methods.where((m) => ['bank_transfer','qris'].contains(m.id)).toList(),
      if (isId)
        l10n.fun_payGroupCard: methods.where((m) => m.id == 'credit_card').toList(),
      // F4: PayPal kini dikirim backend — grup sendiri agar tidak hilang
      // (sebelumnya id 'paypal' tidak masuk grup mana pun).
      'PayPal': methods.where((m) => m.id == 'paypal').toList(),
    };
    return _Card(
      title: l10n.fun_payMethodsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: groups.entries.map((entry) {
          if (entry.value.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Text(entry.key,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.outline,
                        fontWeight: FontWeight.w600)),
              ),
              ...entry.value.map((m) => _MethodTile(
                    method: m,
                    isSelected: selected?.id == m.id,
                    onTap: () => onSelect(m),
                  )),
              const SizedBox(height: 6),
            ],
          );
        }).toList(),
      ),
    );
  }
}
 
/// F4: daftar kartu tersimpan (read-only + ganti julukan). Kartu baru
/// tercatat hanya lewat toggle "Simpan kartu ini" saat bayar dengan kartu
/// kredit — tidak ada input nomor kartu manual di aplikasi.
class _SavedMethodsCard extends StatelessWidget {
  final List<SavedPaymentMethod> methods;
  final VoidCallback onRenamed;
  const _SavedMethodsCard({required this.methods, required this.onRenamed});

  Future<void> _rename(BuildContext context, SavedPaymentMethod m) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: m.label ?? '');
    final label = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.fun_cardNicknameTitle),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.fun_cardNicknameHint,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );
    if (label == null || label.isEmpty || !context.mounted) return;
    final result = await CheckoutRepository()
        .renameSavedMethod(id: m.id, label: label);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] == true
            ? l10n.fun_nicknameUpdated
            : result['message'] ?? l10n.fun_renameCardFailed),
        backgroundColor: result['success'] == true
            ? AppTheme.successColor
            : AppTheme.error,
      ),
    );
    if (result['success'] == true) onRenamed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      title: l10n.fun_savedCardsTitle,
      child: Column(
        children: methods
            .map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.credit_card,
                          size: 20, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.displayName,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            if (m.exp != null)
                              Text(l10n.fun_cardExp(m.exp!),
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: AppTheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      if (m.isPrimary)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                                AppTheme.radiusFull),
                          ),
                          child: Text(l10n.fun_primaryBadge,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary)),
                        ),
                      IconButton(
                        tooltip: l10n.fun_changeNicknameTip,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: AppTheme.outline,
                        onPressed: () => _rename(context, m),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final method;
  final bool isSelected;
  final VoidCallback onTap;
  const _MethodTile({required this.method, required this.isSelected, required this.onTap});
 
  IconData _icon(String id) {
    switch (id) {
      case 'credit_card': return Icons.credit_card;
      case 'bank_transfer': return Icons.account_balance;
      case 'qris': return Icons.qr_code_scanner;
      // PayPal & e-wallet lain memakai ikon dompet generik (Material tidak
      // menyediakan ikon brand PayPal).
      default: return Icons.account_balance_wallet;
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.06)
              : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? AppTheme.primaryContainer : AppTheme.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(_icon(method.id),
                color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text(method.label,
                style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal))),
            if (isSelected) const Icon(Icons.check_circle, color: AppTheme.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
 
class _Card extends StatelessWidget {
  final String? title;
  final Widget child;
  const _Card({this.title, required this.child});
  @override
  Widget build(BuildContext context) {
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
          if (title != null) ...[
            Text(title!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}
 
class _Row extends StatelessWidget {
  final String label, value;
  const _Row(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.onSurfaceVariant)),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
 