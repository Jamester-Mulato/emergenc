import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';
import 'route_screen.dart';

class FacilityScreen extends StatelessWidget {
  const FacilityScreen({
    super.key,
    required this.facility,
    required this.saved,
    required this.onToggleSaved,
  });

  final Facility facility;
  final bool saved;
  final VoidCallback onToggleSaved;

  Future<void> _call(BuildContext context) async {
    if (facility.phone.isEmpty) {
      _snack(context, 'No verified contact is published.');
      return;
    }
    final number = facility.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final opened = await launchUrl(Uri.parse('tel:$number'));
    if (!opened && context.mounted) {
      _snack(context, 'Could not open the dialer. Call ${facility.phone}.');
    }
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: EcTheme.small.copyWith(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: EcColors.forest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _hero(context, top),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        EcPill(
                          label: facility.verification == 'Verified' ? 'LGU verified' : facility.verification,
                          tone: facility.verification == 'Verified' ? EcTone.lime : EcTone.amber,
                          icon: Icons.verified_rounded,
                        ),
                        EcPill(
                          label: facility.publication,
                          tone: facility.isPublished ? EcTone.green : EcTone.amber,
                          icon: Icons.public_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(facility.name, style: EcTheme.title),
                    const SizedBox(height: 5),
                    Text(
                      '${facility.type} · ${facility.ownership}',
                      style: EcTheme.small.copyWith(fontSize: 8.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${facility.address} · ${facility.distance} · ${facility.drive}',
                      style: EcTheme.small.copyWith(fontSize: 8.5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickAction(
                            label: 'Directions',
                            icon: Icons.directions_rounded,
                            primary: true,
                            onTap: () => Navigator.of(context).push(
                              EcPageRoute<void>(
                                builder: (_) => RouteScreen(facility: facility),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _QuickAction(
                            label: 'Call',
                            icon: Icons.call_rounded,
                            onTap: () => _call(context),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _QuickAction(
                            label: saved ? 'Saved' : 'Save',
                            icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            onTap: onToggleSaved,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _InfoCard(
                      title: 'Emergency & hours',
                      trailing: EcPill(
                        label: facility.er,
                        tone: facility.erTone,
                        icon: Icons.schedule_rounded,
                      ),
                      child: Text(
                        'Last verified ${facility.verified} by the City Health Office.',
                        style: EcTheme.small.copyWith(fontSize: 8, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InfoCard(
                      title: 'Services',
                      trailing: EcPill(label: facility.source, tone: EcTone.gray),
                      child: Column(
                        children: [
                          for (final service in facility.services)
                            _ServiceRow(service: service),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InfoCard(
                      title: 'Contact & entrance',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      facility.phone.isEmpty ? 'Not published' : facility.phone,
                                      style: EcTheme.smallStrong.copyWith(fontSize: 10),
                                    ),
                                    Text(
                                      facility.phoneLabel,
                                      style: EcTheme.small.copyWith(fontSize: 8),
                                    ),
                                  ],
                                ),
                              ),
                              if (facility.phone.isNotEmpty)
                                const Icon(Icons.call_rounded, size: 16, color: EcColors.muted),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            facility.entrance,
                            style: EcTheme.small.copyWith(fontSize: 8.5, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InfoCard(
                      title: 'Sources',
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.link_rounded, size: 15, color: EcColors.emerald),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(facility.source, style: EcTheme.smallStrong.copyWith(fontSize: 9)),
                                Text(
                                  '${facility.sourceUrl} · retrieved ${facility.verified}',
                                  style: EcTheme.small.copyWith(fontSize: 7.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: EcColors.amberSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 14, color: EcColors.amber),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Publication does not guarantee admission, treatment, '
                              'or service availability. Call ahead when you can.',
                              style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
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
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, double top) {
    return SizedBox(
      height: 210,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _FacilityHeroPainter())),
          Positioned(
            left: 12,
            right: 12,
            top: top + 8,
            child: Row(
              children: [
                EcRoundButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                  semanticLabel: 'Back',
                ),
                const Spacer(),
                EcRoundButton(
                  icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  onTap: onToggleSaved,
                  semanticLabel: saved ? 'Remove from saved' : 'Save facility',
                ),
                const SizedBox(width: 6),
                EcRoundButton(
                  icon: Icons.ios_share_rounded,
                  onTap: () {},
                  semanticLabel: 'Share',
                ),
              ],
            ),
          ),
          Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: EcColors.lime,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(5),
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3D000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              transform: Matrix4.rotationZ(-0.785398),
              child: Transform.rotate(
                angle: 0.785398,
                child: const Icon(Icons.local_hospital_rounded, size: 16, color: EcColors.forest),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityHeroPainter extends CustomPainter {
  const _FacilityHeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0C3525), EcColors.forest, Color(0xFF04140C)],
        ).createShader(rect),
    );
    final path = Path()
      ..moveTo(-30, size.height * 0.58)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.26, size.width + 30, size.height * 0.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x24C7F26A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(size.width * 0.34, -20),
      Offset(size.width * 0.54, size.height + 20),
      Paint()
        ..color = const Color(0x0FFFFFFF)
        ..strokeWidth = 9,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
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
        height: 52,
        decoration: BoxDecoration(
          color: primary ? EcColors.forest : EcColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: primary ? EcColors.forest : EcColors.line),
          boxShadow: primary ? null : EcShadows.soft,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: primary ? EcColors.lime : EcColors.emerald),
            const SizedBox(height: 3),
            Text(
              label,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 8,
                color: primary ? const Color(0xFFEAF6EE) : EcColors.ink2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.line),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: EcTheme.h3.copyWith(fontSize: 11))),
              ?trailing,
            ],
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service});

  final FacilityService service;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.name, style: EcTheme.smallStrong.copyWith(fontSize: 9)),
                Text(service.status, style: EcTheme.small.copyWith(fontSize: 7.5)),
              ],
            ),
          ),
          EcPill(
            label: service.status.contains('24/7')
                ? 'Open'
                : service.tone == EcTone.amber
                    ? 'Limited'
                    : 'Listed',
            tone: service.tone,
          ),
        ],
      ),
    );
  }
}

