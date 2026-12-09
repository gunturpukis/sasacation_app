
import 'package:flutter/material.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sasacation/data/model/payment_model.dart';
import 'package:sasacation/data/repo/payment_repository.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:sasacation/utils/money.dart';
 
/// PaymentHistoryScreen
///
/// INI BUKAN "Travel Wallet" seperti di mockup `travel_wallet_payments`.
/// Mockup itu menampilkan e-wallet bersaldo — "Total Balance $12,450",
/// "Sasa Points 4,820 pts", kartu virtual, fitur top-up/transfer/bills.
/// SEMUA ITU FIKTIF — Sasacation tidak punya sistem saldo tersimpan;
/// pembayaran real-time per-transaksi lewat Midtrans. Menampilkan saldo
/// palsu ke user itu menyesatkan secara finansial, jadi saya tidak
/// membangunnya.
///
/// Sebagai gantinya, screen ini menampilkan RIWAYAT PEMBAYARAN NYATA dari
/// tabel `payments` — total dibelanjakan (dihitung dari transaksi sukses
/// sungguhan) dan daftar transaksi dengan status apa adanya
/// (success/failed/refunded). Tidak ada top-up, transfer, atau bills — itu
/// fitur yang butuh sistem saldo yang memang tidak ada.
///
/// KONTRAK BACKEND untuk Wallet penuh (bila diputuskan): tabel `wallets`
/// (user_id, balance_cents) + `wallet_transactions` + `loyalty_points`;
/// endpoint GET /wallet (saldo+poin), POST /wallet/topup (via Midtrans),
/// GET /wallet/transactions. Flutter tinggal tambah WalletRepository +
/// kartu saldo di atas riwayat ini — tidak ada perubahan skema UI besar.
class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});
 
  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}
 
class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final _repo = PaymentRepository();
  final _walletRepo = WalletRepository();
  List<PaymentModel> _payments = [];
  double _totalSpent = 0;
  LoyaltyInfo? _loyalty;
  String? _loyaltyError;
  bool _loading = true;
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
    final result = await _repo.getPaymentHistory();
    final error = result['error'] as String?;
    final loyaltyResult = error == null
        ? await _walletRepo.getLoyalty()
        : const LoyaltyRepoResult.failure('Gagal memuat riwayat pembayaran');
    if (!mounted) return;
    setState(() {
      _payments = result['payments'] as List<PaymentModel>;
      _totalSpent = result['totalSpent'] as double;
      _loyalty = loyaltyResult.ok ? loyaltyResult.info : null;
      _loyaltyError = loyaltyResult.ok ? null : loyaltyResult.message;
      _error = error;
      _loading = false;
    });
  }

  /// F9: transfer saldo ke user lain via email. Gagal (mis. saldo kurang)
  /// tampil sebagai snackbar error backend apa adanya.
  Future<void> _transfer() async {
    final l10n = AppLocalizations.of(context);
    final emailCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var saving = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlg) => StatefulBuilder(
        builder: (dlg, setDlg) => AlertDialog(
          title: Text(l10n.me_transferTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.me_recipientEmail,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.me_amountUsd,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.me_transferNote,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dlg, false),
                child: Text(l10n.common_cancel)),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final amount =
                          double.tryParse(amountCtrl.text.trim());
                      if (!emailCtrl.text.contains('@') ||
                          amount == null ||
                          amount <= 0) {
                        return;
                      }
                      setDlg(() => saving = true);
                      final res = await _walletRepo.transfer(
                        email: emailCtrl.text.trim(),
                        amount: amount,
                        note: noteCtrl.text.trim().isEmpty
                            ? null
                            : noteCtrl.text.trim(),
                      );
                      if (!dlg.mounted) return;
                      Navigator.pop(dlg, res['success'] == true);
                      if (mounted && res['success'] != true) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res['message'] ??
                                l10n.me_transferFailed),
                            backgroundColor: AppTheme.error,
                          ),
                        );
                      }
                    },
              child: Text(l10n.me_sendAction),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.me_transferSuccess)),
      );
    }
  }
 
  Widget _loyaltyCard(BuildContext context, LoyaltyInfo info) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusCardOuter),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.me_travelPass,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.onPrimaryContainer.withValues(alpha: 0.2),
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(info.tier,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.me_loyaltyPoints(info.points),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            l10n.me_passMeta(info.passId, info.tripsCompleted),
            style:
                const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  IconData _methodIcon(String method) {
    switch (method) {
      case 'credit_card':
        return Icons.credit_card;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'qris':
        return Icons.qr_code_scanner;
      case 'gopay':
      case 'ovo':
      case 'dana':
        return Icons.account_balance_wallet;
      default:
        return Icons.payment;
    }
  }
 
  Color _statusColor(String status) {
    switch (status) {
      case 'success':
        return AppTheme.successColor;
      case 'failed':
        return AppTheme.error;
      case 'refunded':
        return AppTheme.secondary;
      default:
        return AppTheme.outline;
    }
  }
 
  String _statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'success':
        return l10n.me_statusSuccess;
      case 'failed':
        return l10n.me_statusFailed;
      case 'refunded':
        return l10n.me_statusRefunded;
      default:
        return status;
    }
  }
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: Text(l10n.me_menuPaymentHistory), centerTitle: true),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(AppTheme.spacingGutter),
              child: SasaShimmerList(itemCount: 4),
            )
          : _error != null
          ? SasaErrorStateView(
              title: 'Gagal memuat riwayat pembayaran',
              message: _error,
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // F9: Travel Pass loyalitas — ID member + tier + poin,
                  // semuanya dari GET /loyalty. Tanpa nomor kartu palsu.
                  if (_loyaltyError != null) ...[
                    SasaErrorStateView(
                      title: 'Gagal memuat loyalitas',
                      message: _loyaltyError!,
                      onRetry: _load,
                    ),
                    const SizedBox(height: 16),
                  ]
                  else if (_loyalty != null) ...[
                    _loyaltyCard(context, _loyalty!),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _transfer,
                        icon: const Icon(Icons.send_outlined, size: 18),
                        label: Text(l10n.me_transferTitle),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(
                              color: AppTheme.primaryContainer),
                          padding: const EdgeInsets.symmetric(
                              vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppTheme.radiusButton),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Ringkasan total dibelanjakan — REAL, dihitung dari
                  // transaksi sukses, bukan "saldo" seperti mockup.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.me_totalSpent,
                            style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        MoneyText(_totalSpent,
                            usdDecimals: 2,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(l10n.me_successTxCount(_payments.where((p) => p.status == 'success').length),
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.me_txHistory, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
 
                  if (_payments.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: SasaEmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.me_noTransactions,
                        message: l10n.me_noTransactions,
                      ),
                    )
                  else
                    ..._payments.map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                            boxShadow: AppTheme.elevationSm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryTint,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                                ),
                                child: Icon(_methodIcon(p.method), size: 18, color: AppTheme.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.hotelName,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text('${p.bookingCode} • ${p.paidAt.day}/${p.paidAt.month}/${p.paidAt.year}',
                                        style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  MoneyText(p.amount,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _statusColor(p.status).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                    ),
                                    child: Text(_statusLabel(l10n, p.status),
                                        style: TextStyle(fontSize: 10, color: _statusColor(p.status), fontWeight: FontWeight.w600)),
                                  ),
                                  // F12: tombol invoice hanya untuk baris
                                  // sukses (aturan backend: pending → 422).
                                  if (p.status == 'success')
                                    _InvoiceButton(
                                        transactionId: p.transactionId),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}

/// F12: tombol unduh + buka invoice PDF (satu widget agar spinner
/// loading-nya per-baris, bukan seluruh layar).
class _InvoiceButton extends StatefulWidget {
  final String transactionId;
  const _InvoiceButton({required this.transactionId});

  @override
  State<_InvoiceButton> createState() => _InvoiceButtonState();
}

class _InvoiceButtonState extends State<_InvoiceButton> {
  bool _busy = false;

  Future<void> _download() async {
    setState(() => _busy = true);
    final result = await PaymentRepository()
        .downloadInvoice(widget.transactionId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal mengunduh invoice'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }
    final opened = await OpenFilex.open(result['path'] as String);
    if (!mounted) return;
    if (opened.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)
                .fun_invoiceNoPdfApp(result['path'] as String))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _busy ? null : _download,
      icon: _busy
          ? const SizedBox(
              height: 12,
              width: 12,
              child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.receipt_long_outlined, size: 14),
      label: Text(AppLocalizations.of(context).fun_invoiceButton,
          style: const TextStyle(fontSize: 12)),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}