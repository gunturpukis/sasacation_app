import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/data/model/ai_model.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/ui/widget/sasa_shimmer.dart';

/// Screen: AiOnTripGuideScreen
/// Panduan on-trip Sasa AI — trip context + itinerary dari TripPlan backend
/// (Agent-Based Workflow) dengan token design system v1.1.

class AiOnTripGuideScreen extends StatefulWidget {
  final String tripId;
  final TripPlan? plan;

  const AiOnTripGuideScreen({super.key, required this.tripId, this.plan});

  @override
  State<AiOnTripGuideScreen> createState() => _AiOnTripGuideScreenState();
}

class _AiOnTripGuideScreenState extends State<AiOnTripGuideScreen> {
  final TextEditingController _chatCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  _GuideHeader(plan: plan),
                  _LiveTripBanner(plan: plan),
                  _TelemetryCard(plan: plan),
                  ...plan.days.map((day) => _DayTimelineSection(day: day)),
                  _AiBriefingCard(plan: plan),
                  _AiChatInput(
                    controller: _chatCtrl,
                    sending: _sending,
                    onSend: () => _send(context, l10n),
                  ),
                ],
              ),
      ),
    );
  }

  void _send(BuildContext context, AppLocalizations l10n) {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    _sending = true;
    _chatCtrl.clear();
    // TODO backend: kirim konteks on-trip ke AI companion.
    // Untuk sekarang hanya render balasan lokal agar alur UI tidak dead-end.
    setState(() => _sending = false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.ait_plannerErrorTitle)),
      );
    }
  }
}

class _GuideHeader extends StatelessWidget {
  final TripPlan plan;

  const _GuideHeader({required this.plan});

  @override
  Widget build(BuildContext context) {
    final dayCount = plan.days.length;
    final firstDay = plan.days.isNotEmpty ? plan.days.first : null;
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceContainer,
            foregroundColor: AppTheme.onSurface,
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
        const SizedBox(width: AppTheme.spacingSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Sasa AI Companion',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingSm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTint,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Text(
                      'Hari ${firstDay?.day ?? 1} Dari $dayCount',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                plan.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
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
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'LIVE ON-TRIP • HARI KE-${firstDay?.day ?? 1} DARI ${plan.days.length}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.successText,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Text(
                firstDay?.date ?? '',
                style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.sailing, size: 20, color: AppTheme.primary),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.summary,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final TripPlan plan;

  const _TelemetryCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final firstActivity = plan.days.isNotEmpty && plan.days.first.activities.isNotEmpty
        ? plan.days.first.activities.first
        : null;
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
          Row(
            children: [
              Icon(Icons.satellite_alt, size: 18, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Telemetri Maritim Real-Time',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurface,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.successContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  'BMKG Aman Berlayar',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.successText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            firstActivity?.location ?? '',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            'Latitude/Longitude dan cuaca laut akan disinkronkan dari backend.',
            style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
          ),
        ],
      ),
    );
  }
}

class _DayTimelineSection extends StatelessWidget {
  final TripDay day;

  const _DayTimelineSection({required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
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
              Icon(Icons.explore, size: 20, color: AppTheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  day.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          ...day.activities.map((a) => _ActivityRow(activity: a)),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final TripActivity activity;

  const _ActivityRow({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                activity.time,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Expanded(
                child: Text(
                  activity.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
              Text(
                activity.type,
                style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            activity.location,
            style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
          ),
          if (activity.notes.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingSm),
            Text(
              activity.notes,
              style: TextStyle(fontSize: 12, height: 1.4, color: AppTheme.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}

class _AiBriefingCard extends StatelessWidget {
  final TripPlan plan;

  const _AiBriefingCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.primaryContainer.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Briefing Sasa AI',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            plan.summary,
            style: TextStyle(fontSize: 13, height: 1.5, color: AppTheme.onSurface),
          ),
          if (plan.bestTimeToVisit.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingSm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    plan.bestTimeToVisit,
                    style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AiChatInput extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _AiChatInput({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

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
              Icon(Icons.chat_bubble, size: 18, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Konsultasi Bebas Sasa AI',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mic, size: 18, color: AppTheme.primary),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Tanya Sasa AI seputar arus laut atau menu kapal...',
                    hintStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 13),
                    filled: true,
                    fillColor: AppTheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingMd,
                      vertical: AppTheme.spacingSm,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Material(
                color: AppTheme.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onSend,
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Icon(Icons.send, size: 18, color: AppTheme.onPrimary),
                    ),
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
