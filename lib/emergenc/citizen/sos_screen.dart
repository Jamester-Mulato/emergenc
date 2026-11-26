import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'care/care_data.dart';
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'directory_screen.dart';
import 'facility_screen.dart';
import 'report_flow.dart';

/// The dedicated SOS surface: a live radar, one-tap 911, ambulance request and
/// the nearest ER in the same EmergenC language as the rest of the app.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
      _sweep.value = .2;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final er = CareData.facilities.first;
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Emergency SOS',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: EcColors.sosSoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'SAMPLE',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: EcColors.sos,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 250,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2A0705), Color(0xFF6B1410)],
                    ),
                    borderRadius: BorderRadius.circular(EcRadius.xl),
                    boxShadow: EcShadows.sosGlow,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _sweep,
                        builder: (context, _) => CustomPaint(
                          painter: _SosRadarPainter(sweep: _sweep.value),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _PulseButton(onTap: () => showCall911Dialog(context)),
                          const SizedBox(height: 12),
                          Text(
                            'CALL 911',
                            style: EcTheme.h3.copyWith(
                              fontSize: 18,
                              color: Colors.white,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Sharing your area with the nearest ER',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.my_location_rounded,
                              size: 12,
                              color: EcColors.lime,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'POBLACION 9 · SAMPLE',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: EcColors.lime,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: EcSheenButton(
                    label: 'Request an ambulance',
                    icon: Icons.emergency_rounded,
                    height: 48,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReportFlowScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: EcSheenButton(
                    label: 'Call 911',
                    icon: Icons.call_rounded,
                    tone: EcButtonTone.ghost,
                    height: 46,
                    onPressed: () => showCall911Dialog(context),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Nearest ER',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    Text(
                      '1.2 km · 6 min',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.emerald700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _NearestErCard(
                  facility: er,
                  onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CareFacilityScreen(facility: er),
                    ),
                  ),
                  onRoute: () {
                    state.selectFacility(er.id);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CareRouteScreen(facility: er),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Emergency contacts',
                  style: EcTheme.h3.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 8),
                _ContactRow(
                  label: '911',
                  detail: 'National emergency line',
                  color: EcColors.sos,
                  soft: EcColors.sosSoft,
                  icon: Icons.emergency_rounded,
                  onTap: () => showCall911Dialog(context),
                ),
                const SizedBox(height: 8),
                _ContactRow(
                  label: 'City Health Office / EMS',
                  detail: 'Ambulance desk · sample',
                  color: EcColors.emerald700,
                  soft: EcColors.mint,
                  icon: Icons.emergency_share_rounded,
                  onTap: () => ecSnack(context, 'Calling EMS desk (sample).'),
                ),
                const SizedBox(height: 8),
                _ContactRow(
                  label: 'Ana Cruz',
                  detail: 'Trusted contact · sample',
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                  icon: Icons.person_rounded,
                  onTap: () => ecSnack(context, 'Calling Ana Cruz (sample).'),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DirectoryScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.local_hospital_rounded, size: 16),
                  label: const Text('Open all hospitals and hotlines'),
                ),
                const SizedBox(height: 6),
                Text(
                  '911 is the first line. This screen is a design sample and does '
                  'not dispatch anyone.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseButton extends StatefulWidget {
  const _PulseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_PulseButton> createState() => _PulseButtonState();
}

class _PulseButtonState extends State<_PulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_pulse.value);
          return Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .10 + .06 * t),
              border: Border.all(
                color: Colors.white.withValues(alpha: .35),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: EcColors.sos.withValues(alpha: .35 + .2 * t),
                  blurRadius: 30 + 10 * t,
                  spreadRadius: 4 * t,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.call_rounded, size: 30, color: Colors.white),
                const SizedBox(height: 3),
                Text(
                  'SOS',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NearestErCard extends StatelessWidget {
  const _NearestErCard({
    required this.facility,
    required this.onOpen,
    required this.onRoute,
  });

  final CareFacility facility;
  final VoidCallback onOpen;
  final VoidCallback onRoute;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        children: [
          EcPressable(
            onTap: onOpen,
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    size: 18,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facility.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                      ),
                      Text(
                        '${facility.address} · ${facility.distanceLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${facility.etaMinutes} min',
                  style: EcTheme.number.copyWith(
                    fontSize: 11,
                    color: EcColors.emerald700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _MiniAction(
                  label: 'Call ER',
                  icon: Icons.call_rounded,
                  onTap: () => showCall911Dialog(context),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _MiniAction(
                  label: 'Route',
                  icon: Icons.alt_route_rounded,
                  primary: true,
                  onTap: onRoute,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.label,
    required this.detail,
    required this.color,
    required this.soft,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String detail;
  final Color color;
  final Color soft;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(detail, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                ],
              ),
            ),
            Icon(Icons.call_rounded, size: 15, color: color),
          ],
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? EcColors.emerald700 : EcColors.bg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: primary ? EcColors.emerald700 : EcColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: primary ? Colors.white : EcColors.inkSoft,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: primary ? Colors.white : EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosRadarPainter extends CustomPainter {
  const _SosRadarPainter({required this.sweep});

  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) * .44;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(
        center,
        radius * i / 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: .10),
      );
    }
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      Paint()
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: .07),
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      Paint()
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: .07),
    );
    final angle = sweep * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle - .55,
      1.1,
      true,
      Paint()
        ..shader = SweepGradient(
          startAngle: angle - .55,
          endAngle: angle + .55,
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: .16),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _SosRadarPainter oldDelegate) =>
      oldDelegate.sweep != sweep;
}
