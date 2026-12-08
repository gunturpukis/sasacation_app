import 'package:flutter/material.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/explore_model.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:sasacation/utils/money.dart';
import 'package:sasacation/viewmodel/explore/explore_bloc.dart';

class ExploreGrid extends StatelessWidget {
  const ExploreGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ExploreBloc, ExploreState>(
      builder: (context, state) {
        if (state is ExploreLoading || state is ExploreInitial) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.75,
            ),
            itemCount: 4,
            itemBuilder: (_, __) => const SasaShimmerCard(
              height: double.infinity,
              borderRadius: AppTheme.radiusCardOuter,
            ),
          );
        }
        if (state is ExploreError) {
          return SizedBox(
            height: 240,
            child: SasaErrorStateView(
              title: l10n.fun_emptyExploreTitle,
              message: state.message,
              onRetry: () =>
                  context.read<ExploreBloc>().add(ExploreItemsRequested()),
            ),
          );
        }
        if (state is ExploreLoaded) {
          final items = state.items;
          if (items.isEmpty) {
            return SizedBox(
              height: 240,
              child: SasaEmptyStateView(
                icon: Icons.search_off,
                title: l10n.fun_emptyExploreTitle,
                message: l10n.fun_emptyExploreHint,
              ),
            );
          }
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.75,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => ExploreGridCard(item: items[index]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class ExploreGridCard extends StatelessWidget {
  final ExploreItemModel item;
  const ExploreGridCard({super.key, required this.item});

  void _onTap(BuildContext context) {
    // Navigasi via GoRouter agar deep-link & auth redirect tetap jalan.
    switch (item.type) {
      case 'hotel':
        context.push(AppRouter.hotelDetailPath(item.id));
        break;
      case 'destination':
      case 'restaurant':
        context.push(AppRouter.destinationDetail, extra: item);
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).fun_comingSoonName(item.name))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => _onTap(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.radiusCardOuter),
          boxShadow: AppTheme.elevationSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusCardOuter)),
                  child: Image.network(
                    item.image,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 140,
                      color: AppTheme.surfaceContainerHigh,
                      child: const Icon(Icons.image_not_supported,
                          color: AppTheme.outline),
                    ),
                  ),
                ),
                // Rating badge
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: AppTheme.ratingColor, size: 12),
                        const SizedBox(width: 4),
                        Text(item.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.onSurface)),
                      ],
                    ),
                  ),
                ),
                // Category badge
                Positioned(
                  bottom: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Text(item.category,
                        style: const TextStyle(
                            color: AppTheme.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppTheme.textTertiary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(item.location,
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textTertiary),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (item.price > 0) ...[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        MoneyText(item.price,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.accentColor)),
                        if (item.type == 'hotel')
                          Text(l10n.common_perNight,
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textTertiary)),
                        if (item.type == 'restaurant')
                          Text(l10n.fun_perPerson,
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textTertiary)),
                      ],
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryContainer.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                      child: Text(l10n.fun_freeLabel,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentColor)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
