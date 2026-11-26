import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_mapbox.dart';
import 'alerts_models.dart';
import 'alerts_painters.dart';
import 'alerts_widgets.dart';

class AlertsMapPanel extends StatefulWidget {
  const AlertsMapPanel({
    super.key,
    required this.onOpenIncident,
    required this.onPrivacy,
  });

  final ValueChanged<NearbyAlert> onOpenIncident;
  final VoidCallback onPrivacy;

  @override
  State<AlertsMapPanel> createState() => _AlertsMapPanelState();
}

class _AlertsMapPanelState extends State<AlertsMapPanel>
    with SingleTickerProviderStateMixin {
  EcCluster? _filter;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<NearbyAlert> get _visible => _filter == null
      ? AlertsSample.nearby
      : AlertsSample.nearby.where((alert) => alert.cluster == _filter).toList();

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final visible = _visible;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlertsSectionTitle(
          eyebrow: 'Approximate areas',
          title: 'Nearby medical activity',
          subtitle: 'Merged medical requests. No names or exact addresses.',
          trailing: EcPressable(
            onTap: widget.onPrivacy,
            child: const ReportsPrivacyChip(),
          ),
          bottom: 8,
        ),
        Container(
          height: 232,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(EcRadius.xl),
            border: Border.all(color: EcColors.border),
            boxShadow: EcShadows.panel,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: EcMapboxView(
                  center: const EcMapLatLng(9.1224, 125.5347),
                  zoom: 12.8,
                  markerLabel: 'Nearby medical activity',
                  markerColor: EcColors.emerald700,
                  radius: 0,
                  fallback: Stack(
                    fit: StackFit.expand,
                    children: [
                      const CustomPaint(painter: AlertMapPainter()),
                      if (!reduce)
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => CustomPaint(
                            painter: AlertRadarPainter(
                              sweep: _controller.value,
                              color: EcColors.emerald700,
                              points: [
                                for (final alert in visible)
                                  Offset(alert.x, alert.y),
                              ],
                            ),
                          ),
                        )
                      else
                        CustomPaint(
                          painter: AlertRadarPainter(
                            sweep: .20,
                            color: EcColors.emerald700,
                            points: [
                              for (final alert in visible)
                                Offset(alert.x, alert.y),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (!EcMapbox.isConfigured)
                for (final alert in visible)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 232 * alert.y - 12,
                    child: Align(
                      alignment: Alignment(alert.x * 2 - 1, 0),
                      child: _AlertMapPin(alert: alert),
                    ),
                  ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: EcShadows.soft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.radar_rounded,
                        size: 12,
                        color: EcColors.emerald700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${visible.length} AREAS',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: EcColors.emerald800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.emerald900.withValues(alpha: .86),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    'LAST 3 HOURS',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      letterSpacing: .6,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(left: 10, bottom: 10, child: AlertsMapLegend()),
              Positioned(
                right: 10,
                bottom: 10,
                child: EcPressable(
                  onTap: () => EcHaptics.tap(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: EcShadows.soft,
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: EcColors.emerald700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              _MapFilter(
                label: 'All areas',
                selected: _filter == null,
                color: EcColors.emerald700,
                onTap: () => setState(() => _filter = null),
              ),
              for (final cluster in const [
                EcCluster.fire,
                EcCluster.road,
                EcCluster.disaster,
                EcCluster.medical,
                EcCluster.peace,
              ]) ...[
                const SizedBox(width: 5),
                _MapFilter(
                  label: cluster.shortLabel,
                  selected: _filter == cluster,
                  color: cluster.color,
                  icon: cluster.icon,
                  onTap: () => setState(() => _filter = cluster),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < visible.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == visible.length - 1 ? 0 : 6),
            child: AlertsNearbyRow(
              alert: visible[i],
              onTap: () => widget.onOpenIncident(visible[i]),
            ),
          ),
        if (visible.isEmpty)
          AlertsPanel(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 18,
                  color: EcColors.mutedSoft,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'No sample areas in this filter.',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _filter = null),
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ReportsPrivacyChip extends StatelessWidget {
  const ReportsPrivacyChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: EcColors.blueSoft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.blueLine),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.visibility_off_rounded,
            size: 11,
            color: EcColors.blue800,
          ),
          const SizedBox(width: 3),
          Text(
            'Privacy-safe',
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: EcColors.blue800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapFilter extends StatelessWidget {
  const _MapFilter({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withValues(alpha: .84),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? color : EcColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 10, color: selected ? Colors.white : color),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: EcTheme.label.copyWith(
                fontSize: 10.5,
                color: selected ? Colors.white : EcColors.inkSoft,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertMapPin extends StatelessWidget {
  const _AlertMapPin({required this.alert});

  final NearbyAlert alert;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: () => EcHaptics.tap(),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: alert.cluster.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: alert.cluster.color.withValues(alpha: .30),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(alert.cluster.icon, size: 12, color: Colors.white),
      ),
    );
  }
}

class AlertsMapLegend extends StatelessWidget {
  const AlertsMapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(9),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final cluster in const [
            EcCluster.fire,
            EcCluster.road,
            EcCluster.disaster,
            EcCluster.medical,
          ]) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: cluster.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 2),
            Text(cluster.shortLabel, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            const SizedBox(width: 5),
          ],
        ],
      ),
    );
  }
}

class AlertsLocationCard extends StatelessWidget {
  const AlertsLocationCard({
    super.key,
    required this.sharing,
    required this.onChanged,
  });

  final bool sharing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: sharing ? EcColors.mint : EcColors.surface2,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              sharing ? Icons.my_location_rounded : Icons.location_off_rounded,
              size: 17,
              color: sharing ? EcColors.emerald700 : EcColors.muted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Approximate area only',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  sharing
                      ? 'Your barangay is used for nearby alerts. Exact coordinates stay private.'
                      : 'Location is off. Nearby alerts are based on your saved barangay.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
          Switch(value: sharing, onChanged: onChanged),
        ],
      ),
    );
  }
}

class AlertsPrivacySheetBody extends StatelessWidget {
  const AlertsPrivacySheetBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in const [
          (
            Icons.location_on_rounded,
            'Barangay-level area',
            'Nearby alerts use a rough area, never a street address.',
            EcColors.emerald700,
            EcColors.mint,
          ),
          (
            Icons.visibility_off_rounded,
            'No names on the map',
            'Pins are merged reports. Neighbors never see who sent them.',
            EcColors.blue800,
            EcColors.blueSoft,
          ),
          (
            Icons.lock_rounded,
            'Restricted cases stay hidden',
            'Welfare cases are excluded from the public nearby map.',
            EcColors.violet,
            EcColors.violetSoft,
          ),
          (
            Icons.timer_rounded,
            'Short memory',
            'Sample nearby alerts age out after three hours.',
            EcColors.amber800,
            EcColors.amberSoft,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EcIconTile(icon: row.$1, color: row.$4, soft: row.$5, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.$2,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        row.$3,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class AlertsMiniMapCard extends StatefulWidget {
  const AlertsMiniMapCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<AlertsMiniMapCard> createState() => _AlertsMiniMapCardState();
}

class _AlertsMiniMapCardState extends State<AlertsMiniMapCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      onTap: widget.onOpen,
      child: Column(
        children: [
          Row(
            children: [
              Text('CITY MAP', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
              const Spacer(),
              Text('rough areas', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              const SizedBox(width: 3),
              const Icon(
                Icons.open_in_full_rounded,
                size: 11,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 78,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(
                    painter: AlertMapPainter(showLabels: false),
                  ),
                  CustomPaint(
                    painter: AlertRadarPainter(
                      sweep: _controller.value,
                      color: EcColors.emerald700,
                      points: const [
                        Offset(.30, .34),
                        Offset(.62, .52),
                        Offset(.42, .72),
                        Offset(.78, .28),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsNearbySummary extends StatelessWidget {
  const AlertsNearbySummary({super.key});

  @override
  Widget build(BuildContext context) {
    final total = AlertsSample.nearby.length;
    final clusters = AlertsSample.nearby.map((e) => e.cluster).toSet().length;
    return Row(
      children: [
        Expanded(
          child: AlertsMetricTile(
            value: '$total',
            label: 'Areas',
            icon: Icons.place_rounded,
            color: EcColors.emerald700,
            soft: EcColors.mint,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: AlertsMetricTile(
            value: '$clusters',
            label: 'Clusters',
            icon: Icons.category_rounded,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: AlertsMetricTile(
            value:
                '${AlertsSample.nearby.fold<int>(0, (sum, e) => sum + e.reports)}',
            label: 'Reports',
            icon: Icons.groups_rounded,
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
        ),
      ],
    );
  }
}

class AlertsMapGridPainter extends CustomPainter {
  const AlertsMapGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = EcColors.border.withValues(alpha: .55)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      math.min(size.width, size.height) * .34,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = EcColors.emerald300,
    );
  }

  @override
  bool shouldRepaint(covariant AlertsMapGridPainter oldDelegate) => false;
}
