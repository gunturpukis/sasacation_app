import 'package:flutter/material.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/ai_model.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';
import 'package:sasacation/utils/money.dart';

/// Screen: LiveCompanionScreen
/// HUD live on-trip — status trip, weather alert/reroute, AI contextual
/// co-pilot, live itinerary & buffer monitoring, quick travel utilities.

class LiveCompanionScreen extends StatefulWidget {
  final String tripId;
  final TripPlan? plan;

  const LiveCompanionScreen({super.key, required this.tripId, this.plan});

  @override
  State<LiveCompanionScreen> createState() => _LiveCompanionScreenState();
}

class _LiveCompanionScreenState extends State<LiveCompanionScreen> {
  final TextEditingController _promptCtrl = TextEditingController();

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return Scaffold(
      body: SafeArea(
        child: plan == null
            ? const Center(child: SasaShimmerCard(height: 220))
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spacingGutter,
                  AppTheme.spacingMd,
                  AppTheme.spacingGutter,
                  AppTheme.spacingXl,
                ),
                children: [
                  _LiveHeader(),
                  _LiveTripBanner(plan: plan),
                  _WeatherAlertCard(),
                  _CoPilotCard(plan: plan, controller: _promptCtrl, onPrompt: _sendPrompt),
                  _LiveItineraryCard(plan: plan),
                  _QuickUtilities(onUtility: _openUtility),
                  _HyperLocalRadar(),
                ],
              ),
      ),
    );
  }

  void _sendPrompt() {
    final text = _promptCtrl.text.trim();
    if (text.isEmpty) return;
    _promptCtrl.clear();
  }

  void _openUtility() {
    // TODO backend/navigation: hook utility action (voice translator, lens,
    // currency split, SOS) ke layar + API masing-masing.
  }
}

class _LiveHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(AppTheme.radius12),
          ),
          child: Icon(Icons.flight_takeoff, size: 20, color: AppTheme.onPrimary),
        ),
        const SizedBox(width: AppTheme.spacingSm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sasacation',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
            Text(
              'Travel OS',
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.textTertiary,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_outlined),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceContainer,
            foregroundColor: AppTheme.onSurface,
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person, size: 18, color: AppTheme.onPrimary),
        ),
      ],
    );
  }
}

class _LiveTripBanner extends StatelessWidget {
  final TripPlan plan;

  const _LiveTripBanner({required this.plan});

  @override
  Widget build(BuildContext context) {
    final firstDay = plan.days.isNotEmpty ? plan.days.first : null;
    return Container(
      padding: EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppTheme.tertiary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Live Trip: Bali Day ${firstDay?.day ?? 1} of ${plan.days.length}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  '29°C',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherAlertCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      padding: EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.secondaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppTheme.radius12),
            ),
            child: Icon(Icons.thunderstorm, size: 18, color: AppTheme.onSecondaryContainer),
          ),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seminyak & Tanah Lot Radar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.secondary,
                  ),
                ),
                Text(
                  'Humid • Rain predicted in 45m at Tanah Lot',
                  style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondaryContainer,
              foregroundColor: AppTheme.onSecondaryContainer,
              minimumSize: const Size(44, 44),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: const Text('Auto-Reroute'),
          ),
        ],
      ),
    );
  }
}

class _CoPilotCard extends StatelessWidget {
  final TripPlan plan;
  final TextEditingController controller;
  final VoidCallback onPrompt;

  const _CoPilotCard({required this.plan, required this.controller, required this.onPrompt});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [AppTheme.primary, AppTheme.surfaceTint],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(Icons.auto_awesome, size: 18, color: AppTheme.onPrimaryContainer),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                Text(
                  'Sasa Contextual Co-Pilot',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onPrimaryContainer,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    'Proactive Mode',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.near_me, size: 18, color: AppTheme.primaryContainer),
                      const SizedBox(width: AppTheme.spacingSm),
                      Text(
                        'Approaching next destination',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Batu Bolong Beach is 15 mins away (approx. 2.1 km).',
                    style: TextStyle(fontSize: 13, color: AppTheme.primaryContainer),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Divider(height: 1, color: AppTheme.primaryContainer.withValues(alpha: 0.3)),
                  const SizedBox(height: AppTheme.spacingSm),
                  Row(
                    children: [
                      Icon(Icons.eco, size: 18, color: AppTheme.primaryContainer),
                      const SizedBox(width: AppTheme.spacingSm),
                      Text(
                        'Smart Recommendation',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Grab fresh cold coconut at Warung Nyoman before peak surf tide at 15:30.',
                    style: TextStyle(fontSize: 13, color: AppTheme.primaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(Icons.chat_bubble_outline, size: 18, color: AppTheme.primaryContainer),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => onPrompt(),
                      decoration: InputDecoration(
                        hintText: 'Ask Sasa anything nearby...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: AppTheme.primaryContainer.withValues(alpha: 0.7),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppTheme.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic, size: 18, color: AppTheme.ctaDeep),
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

class _LiveItineraryCard extends StatelessWidget {
  final TripPlan plan;

  const _LiveItineraryCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      padding: EdgeInsets.all(AppTheme.spacingMd),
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
              Icon(Icons.flag_circle, size: 20, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Live Itinerary Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryContainer.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  'ON SCHEDULE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Center(
              child: Icon(Icons.photo_library, size: 40, color: AppTheme.outline),
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Echo Beach Surf Watch & Chilled Coconut',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            'Travel Fatigue Tracker — Low (32%)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 32,
                height: 8,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: const [AppTheme.tertiary, AppTheme.primary],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickUtilities extends StatelessWidget {
  final VoidCallback onUtility;

  const _QuickUtilities({required this.onUtility});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Quick Travel Utilities',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                'Instant OS',
                style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.spacingSm,
            crossAxisSpacing: AppTheme.spacingSm,
            childAspectRatio: 1.35,
            children: [
              _UtilityCard(
                icon: Icons.translate,
                iconBg: AppTheme.primaryContainer,
                iconFg: AppTheme.onPrimaryContainer,
                title: 'Voice Translator',
                subtitle: 'ID ↔ EN Live speech',
                action: 'Tap to speak',
              ),
              _UtilityCard(
                icon: Icons.center_focus_strong,
                iconBg: AppTheme.secondaryContainer,
                iconFg: AppTheme.ctaDeep,
                title: 'Local Lens',
                subtitle: 'Halal & dietary scanner',
                action: 'Open Scanner',
              ),
              _UtilityCard(
                icon: Icons.currency_exchange,
                iconBg: AppTheme.surfaceContainerHighest,
                iconFg: AppTheme.onSurfaceVariant,
                title: 'Currency & Split',
                subtitle: ForexService.rateListenable.value == null
                    ? 'Kurs belum tersedia'
                    : '1 USD ≈ ${Money.format(1, rate: ForexService.rateListenable.value)}',
                action: 'Split Bill',
              ),
              _UtilityCard(
                icon: Icons.emergency,
                iconBg: AppTheme.errorContainer,
                iconFg: AppTheme.onErrorContainer,
                title: 'SOS & Embassy',
                subtitle: 'Zero-data cache ready',
                action: 'Emergency 112',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UtilityCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final String action;

  const _UtilityCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(icon, size: 22, color: iconFg),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant)),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            action,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: iconFg),
          ),
        ],
      ),
    );
  }
}

class _HyperLocalRadar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.radar, size: 20, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Hyper-Local Radar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  '98% Safety Score',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Center(
              child: Icon(Icons.map, size: 40, color: AppTheme.outline),
            ),
          ),
        ],
      ),
    );
  }
}
