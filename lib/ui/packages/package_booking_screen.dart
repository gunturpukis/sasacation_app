import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/package_model.dart';
import 'package:sasacation/data/repo/package_repository.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/ui/packages/package_widgets.dart';

class PackageBookingScreen extends StatefulWidget {
  final TravelPackage package;
  final Departure departure;
  const PackageBookingScreen({
    super.key,
    required this.package,
    required this.departure,
  });

  @override
  State<PackageBookingScreen> createState() => _PackageBookingScreenState();
}

class _PackageBookingScreenState extends State<PackageBookingScreen> {
  final PackageRepository _repo = PackageRepository();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final List<_ParticipantForm> _participants = [];

  bool _submitting = false;

  int get _maxParticipants =>
      widget.departure.seatsAvailable > 0 ? widget.departure.seatsAvailable : 1;

  @override
  void initState() {
    super.initState();
    _participants.add(_ParticipantForm());
  }

  @override
  void dispose() {
    for (final p in _participants) {
      p.dispose();
    }
    super.dispose();
  }

  void _addParticipant() {
    if (_participants.length >= _maxParticipants) return;
    setState(() => _participants.add(_ParticipantForm()));
  }

  void _removeParticipant(int index) {
    if (_participants.length <= 1) return;
    setState(() {
      _participants.removeAt(index).dispose();
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_participants.isEmpty) return;

    setState(() => _submitting = true);
    final result = await _repo.createBooking(
      packageId: widget.package.id,
      departureId: widget.departure.id,
      participants: _participants
          .map((p) => ParticipantInput(
                fullName: p.fullName.text.trim(),
                email: p.email.text.trim(),
                phone: p.phone.text.trim(),
              ))
          .toList(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    final l10n = AppLocalizations.of(context);
    if (result['success'] == true) {
      final booking = result['booking'] as PackageBooking?;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.pkg_bookingCreated),
          content: booking == null
              ? null
              : Text(l10n.pkg_bookingCodeValue(booking.bookingCode)),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.common_ok),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (booking != null) {
        context.pushReplacement(
            AppRouter.packageBookingDetailPath(booking.id));
      } else {
        context.pop();
      }
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (result['message'] as String?) ?? l10n.pkg_bookingFailed,
        ),
        backgroundColor: AppTheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final departure = widget.departure;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pkg_bookingTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: AppTheme.softCardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.package.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.event,
                          size: 15, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          formatPackageDateRange(
                              departure.departureAt, departure.returnAt),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.event_seat_outlined,
                          size: 15, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.pkg_seatsLeft(departure.seatsAvailable),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.pkg_pricePerPerson,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.outline),
                      ),
                      Text(
                        formatPackageMoney(departure.unitPrice,
                            currency: departure.currency),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.pkg_participants,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_participants.length}/$_maxParticipants',
                  style:
                      const TextStyle(fontSize: 13, color: AppTheme.outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._participants.asMap().entries.map(
                  (entry) => _ParticipantCard(
                    index: entry.key,
                    form: entry.value,
                    canRemove: _participants.length > 1,
                    onRemove: () => _removeParticipant(entry.key),
                  ),
                ),
            if (_participants.length < _maxParticipants)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addParticipant,
                  icon: const Icon(Icons.person_add_alt, size: 18),
                  label: Text(l10n.pkg_addParticipant),
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppTheme.outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.pkg_totalAtServer,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: AppTheme.heroButtonStyle,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppTheme.onCta),
                      )
                    : Text(l10n.pkg_submitBooking),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantForm {
  final TextEditingController fullName = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();

  void dispose() {
    fullName.dispose();
    email.dispose();
    phone.dispose();
  }
}

class _ParticipantCard extends StatelessWidget {
  final int index;
  final _ParticipantForm form;
  final bool canRemove;
  final VoidCallback onRemove;

  const _ParticipantCard({
    required this.index,
    required this.form,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.pkg_participantNumber(index + 1),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              if (canRemove)
                IconButton(
                  tooltip: l10n.common_delete,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: AppTheme.error),
                ),
            ],
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: form.fullName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.pkg_fullName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.pkg_fullNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: form.email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.pkg_emailOptional,
              prefixIcon: const Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: form.phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.pkg_phoneOptional,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
