import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../../../widgets/ec_widgets.dart' show EcSeverityBadge;
import '../lgu_web_kit.dart';
import 'command_models.dart';
import 'command_painters.dart';

class CmdMapCard extends StatefulWidget {
  const CmdMapCard({super.key, required this.onFocus});

  final ValueChanged<CmdIncident> onFocus;

  @override
  State<CmdMapCard> createState() => _CmdMapCardState();
}

class _CmdMapCardState extends State<CmdMapCard>
    with SingleTickerProviderStateMixin {
  String _filter = 'All clusters';
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  List<CmdMapPin> get _pins {
    if (_filter == 'All clusters') return CmdSample.mapPins;
    return CmdSample.mapPins
        .where((pin) => pin.cluster.shortLabel == _filter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final pins = _pins;
    return _Panel(
      title: 'Live incident map',
      meta: 'Pins are approximate and anonymized',
      trailing: const LguWebChip(
        label: 'DEMO MAP',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final filter in CmdSample.filters)
                _MapFilter(
                  label: filter,
                  selected: _filter == filter,
                  onTap: () => setState(() => _filter = filter),
                ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            height: 358,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: EcColors.border),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(painter: CmdMapPainter()),
                Positioned(
                  right: -36,
                  top: -36,
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Opacity(
                      opacity: .32,
                      child: EcLottie('halo', fill: true),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _sweep,
                  builder: (context, _) => CustomPaint(
                    painter: CmdRadarPainter(
                      sweep: _sweep.value,
                      color: EcColors.emerald700,
                      showCrosshair: false,
                      points: [for (final pin in pins) Offset(pin.x, pin.y)],
                    ),
                  ),
                ),
                for (final pin in pins)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 358 * pin.y - 15,
                    child: Align(
                      alignment: Alignment(pin.x * 2 - 1, 0),
                      child: _MapPin(pin: pin),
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
                          '${pins.length} ACTIVE AREAS',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 8,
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
                      color: EcColors.emerald900.withValues(alpha: .88),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      'LAST 3 HOURS',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 7,
                        letterSpacing: .6,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(left: 10, bottom: 10, child: _Legend()),
                Positioned(
                  right: 10,
                  bottom: 10,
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
              ],
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 12,
                color: EcColors.mutedSoft,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Nearby pins are merged sample reports. Exact locations stay inside a case.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ),
              Text(
                'Open map',
                style: EcTheme.tiny.copyWith(
                  fontSize: 8.5,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: EcColors.emerald700,
              ),
            ],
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
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? EcColors.emerald700 : EcColors.inkSoft;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald300 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 8.5,
            color: color,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.pin});

  final CmdMapPin pin;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: () => EcHaptics.tap(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: pin.cluster.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: pin.cluster.color.withValues(alpha: .32),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Icon(pin.cluster.icon, size: 13, color: Colors.white),
          ),
          if (pin.count > 1)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
                boxShadow: EcShadows.soft,
              ),
              child: Text(
                '${pin.count}',
                style: EcTheme.tiny.copyWith(
                  fontSize: 6.5,
                  fontWeight: FontWeight.w800,
                  color: pin.cluster.color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(9),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final cluster in const [
            EcCluster.fire,
            EcCluster.medical,
            EcCluster.disaster,
            EcCluster.road,
            EcCluster.peace,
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
            Text(
              cluster.shortLabel,
              style: EcTheme.tiny.copyWith(fontSize: 6.5),
            ),
            const SizedBox(width: 5),
          ],
        ],
      ),
    );
  }
}

class CmdMapSideList extends StatelessWidget {
  const CmdMapSideList({super.key, required this.onFocus});

  final ValueChanged<CmdIncident> onFocus;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Incident queue',
      meta: 'Priority order',
      trailing: const LguWebChip(
        label: '5 OPEN',
        color: EcColors.sos,
        soft: EcColors.sosSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.incidents.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.incidents.length - 1 ? 0 : 8,
              ),
              child: _QuickIncident(
                incident: CmdSample.incidents[i],
                onTap: () => onFocus(CmdSample.incidents[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickIncident extends StatelessWidget {
  const _QuickIncident({required this.incident, required this.onTap});

  final CmdIncident incident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: incident.cluster.soft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              incident.cluster.icon,
              size: 14,
              color: incident.cluster.color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        incident.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 10),
                      ),
                    ),
                    Text(
                      incident.time,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 8,
                        color: incident.status == 'Sent'
                            ? EcColors.sos
                            : EcColors.muted,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Text(
                  incident.place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    EcSeverityBadge(incident.severity, fontSize: 7.5),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: incident.cluster.soft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        incident.status,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 6.5,
                          color: incident.cluster.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.meta,
    required this.trailing,
    required this.child,
  });

  final String title;
  final String meta;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 1),
                      Text(meta, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
          const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: const EdgeInsets.all(12), child: child),
        ],
      ),
    );
  }
}
