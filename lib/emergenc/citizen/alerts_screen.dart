import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import 'alerts/alerts_models.dart';

/// Official advisories only. EmergenC relays what an official source published;
/// it does not collect citizen reports, show nearby incidents, or estimate ER
/// waits or ambulance coverage.
class CitizenAlertsScreen extends StatelessWidget {
  const CitizenAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = [...AlertsSample.official]
      ..sort((a, b) {
        if (a.pinned == b.pinned) return 0;
        return a.pinned ? -1 : 1;
      });

    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Advisories',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    EcPill(
                      label: 'SAMPLE',
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                      fontSize: 10.5,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Official notices',
                  style: EcTheme.h1.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 4),
                Text(
                  'Published by the City Health Office, PAGASA or NDRRMC and '
                  'relayed by CDRRMO. EmergenC does not collect reports or show '
                  'incident activity.',
                  style: EcTheme.caption.copyWith(height: 1.45),
                ),
                const SizedBox(height: 16),
                for (final alert in alerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AdvisoryCard(
                      alert: alert,
                      onOpen: () => _open(context, alert),
                    ),
                  ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EcColors.surface2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: EcColors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'For an emergency, call 911. EmergenC does not receive '
                          'that call or dispatch anyone. Advisories here are a '
                          'sample until an LGU publishes its own.',
                          style: EcTheme.tiny.copyWith(fontSize: 10, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, AlertItem alert) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: BoxDecoration(
          color: EcColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: EcShadows.floating,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: EcColors.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: EcTheme.h3.copyWith(fontSize: 18),
                      ),
                    ),
                    EcPressable(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: EcColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${alert.source.label} · ${alert.time} · ${alert.location}',
                  style: EcTheme.tiny.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 10),
                Text(
                  alert.body,
                  style: EcTheme.body.copyWith(fontSize: 12, height: 1.5),
                ),
                if (alert.validUntil != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Valid until ${alert.validUntil}',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: EcColors.amber800,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'This is a relay of an official notice. It is not a request, a '
                  'case, or a response status.',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdvisoryCard extends StatelessWidget {
  const _AdvisoryCard({required this.alert, required this.onOpen});

  final AlertItem alert;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tone = _tone(alert.level);
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tone.$2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(alert.kind.icon, size: 17, color: tone.$1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: EcTheme.smallStrong.copyWith(fontSize: 12),
                        ),
                      ),
                      if (alert.pinned)
                        const Icon(
                          Icons.push_pin_rounded,
                          size: 13,
                          color: EcColors.amber800,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.body.copyWith(fontSize: 11, height: 1.4),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${alert.source.label} · ${alert.time}',
                    style: EcTheme.tiny.copyWith(fontSize: 9.5),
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

(Color, Color) _tone(AlertLevel level) => switch (level) {
  AlertLevel.critical => (EcColors.red700, EcColors.redSoft),
  AlertLevel.warning => (EcColors.amber800, EcColors.amberSoft),
  AlertLevel.watch => (EcColors.blue800, EcColors.blueSoft),
  AlertLevel.information => (EcColors.emerald700, EcColors.mint),
};
