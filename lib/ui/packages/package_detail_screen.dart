import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/package_model.dart';
import 'package:sasacation/data/repo/package_repository.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/ui/packages/package_widgets.dart';
import 'package:sasacation/viewmodel/auth/auth_bloc.dart';

class PackageDetailScreen extends StatefulWidget {
  final String packageId;
  const PackageDetailScreen({super.key, required this.packageId});

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  final PackageRepository _repo = PackageRepository();
  bool _loading = true;
  PackageDetail? _detail;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final detail = await _repo.getPackage(widget.packageId);
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
    });
  }

  Future<void> _startBooking(TravelPackage package, Departure departure) async {
    final extra = <String, dynamic>{
      'package': package,
      'departure': departure,
    };
    final loggedIn = context.read<AuthBloc>().state is AuthAuthenticated;
    if (loggedIn) {
      context.push(AppRouter.packageBookPath(package.id), extra: extra);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final goLogin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.pkg_loginToBook),
        content: Text(l10n.pkg_loginToBookMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.auth_loginButton),
          ),
        ],
      ),
    );
    if (goLogin == true && mounted) {
      context.push(
        AppRouter.login,
        extra: {
          'redirectRoute': AppRouter.packageBookPath(package.id),
          'redirectExtra': extra,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.package.title ?? l10n.pkg_title),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : detail == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 56, color: AppTheme.outline),
                        const SizedBox(height: 12),
                        Text(l10n.pkg_notFound),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _load,
                          child: Text(l10n.common_retry),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      PackageCover(
                        url: detail.package.coverImage,
                        height: 210,
                        borderRadius: BorderRadius.zero,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail.package.title,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            if (detail.package.organizationName != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                detail.package.organizationName!,
                                style: const TextStyle(
                                    color: AppTheme.outline, fontSize: 13),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (detail.package.destination != null)
                                  _Tag(
                                    icon: Icons.location_on_outlined,
                                    label: detail.package.destination!,
                                  ),
                                if (detail.package.durationDays != null)
                                  _Tag(
                                    icon: Icons.schedule,
                                    label: l10n.pkg_durationDays(
                                        detail.package.durationDays!),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatPackageMoney(detail.package.basePrice,
                                      currency: detail.package.currency),
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primary),
                                ),
                                Text(
                                  ' ${l10n.pkg_perPerson}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.outline),
                                ),
                              ],
                            ),
                            if (detail.package.description != null &&
                                detail.package.description!.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _SectionTitle(l10n.pkg_overview),
                              const SizedBox(height: 8),
                              Text(
                                detail.package.description!,
                                style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.55,
                                    color: AppTheme.onSurfaceVariant),
                              ),
                            ],
                            if (detail.inclusions.isNotEmpty ||
                                detail.exclusions.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              if (detail.inclusions.isNotEmpty) ...[
                                _SectionTitle(l10n.pkg_inclusions),
                                const SizedBox(height: 8),
                                ...detail.inclusions.map(
                                  (e) => _BulletLine(
                                    text: e,
                                    icon: Icons.check_circle_outline,
                                    color: AppTheme.successColor,
                                  ),
                                ),
                              ],
                              if (detail.exclusions.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                _SectionTitle(l10n.pkg_exclusions),
                                const SizedBox(height: 8),
                                ...detail.exclusions.map(
                                  (e) => _BulletLine(
                                    text: e,
                                    icon: Icons.remove_circle_outline,
                                    color: AppTheme.error,
                                  ),
                                ),
                              ],
                            ],
                            if (detail.itinerary.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _SectionTitle(l10n.pkg_itinerary),
                              const SizedBox(height: 8),
                              ...detail.itinerary.map(
                                (day) => Card(
                                  color: AppTheme.surfaceContainerLowest,
                                  margin: const EdgeInsets.only(bottom: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusLg),
                                  ),
                                  child: ExpansionTile(
                                    shape: const Border(),
                                    tilePadding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    title: Text(
                                      '${l10n.pkg_day(day.dayNumber)}'
                                      '${day.title != null ? ' · ${day.title}' : ''}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    childrenPadding:
                                        const EdgeInsets.fromLTRB(
                                            16, 0, 16, 12),
                                    children: [
                                      if (day.description != null &&
                                          day.description!.isNotEmpty)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text(day.description!),
                                          ),
                                        ),
                                      ...day.activities.map(
                                        (a) => _BulletLine(
                                          text: a.time != null
                                              ? '${a.time} · ${a.title}'
                                              : a.title,
                                          icon: Icons.circle,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            _SectionTitle(l10n.pkg_departures),
                            const SizedBox(height: 8),
                            if (detail.departures.isEmpty)
                              Text(
                                l10n.pkg_noDepartures,
                                style:
                                    const TextStyle(color: AppTheme.outline),
                              )
                            else
                              ...detail.departures.map(
                                (departure) => _DepartureCard(
                                  departure: departure,
                                  onBook: () => _startBooking(
                                      detail.package, departure),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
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

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Tag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const _BulletLine({
    required this.text,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 14, height: 1.4, color: AppTheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _DepartureCard extends StatelessWidget {
  final Departure departure;
  final VoidCallback onBook;
  const _DepartureCard({required this.departure, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookable = departure.isBookable;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event,
                        size: 15, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        formatPackageDateRange(
                            departure.departureAt, departure.returnAt),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bookable
                      ? l10n.pkg_seatsLeft(departure.seatsAvailable)
                      : l10n.pkg_soldOut,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        bookable ? AppTheme.outline : AppTheme.error,
                  ),
                ),
                const SizedBox(height: 6),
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
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: bookable ? onBook : null,
            child: Text(l10n.pkg_bookNow),
          ),
        ],
      ),
    );
  }
}
