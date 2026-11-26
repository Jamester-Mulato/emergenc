import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_mapbox.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'tracking/tracking_sheets.dart';
import 'tracking/tracking_widgets.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.report});

  final EcReport report;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final done = report.status == EcReportStatus.resolved;
    final offices = report.offices.isEmpty
        ? <String>[
            report.primary,
            report.backup,
            ...report.cluster.supportOffices,
          ]
        : report.offices;

    return EcPageScaffold(
      bottomBar: TrackBottomBar(
        done: done,
        onUpdate: () => _addUpdate(context, state),
        onCall: () => showCall911Dialog(context),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          120,
        ),
        children: [
          EcTopBar(
            eyebrow: report.id,
            title: 'Request status',
            subtitle: 'Live view · demo statuses',
            showBack: true,
            actions: [
              EcIconCircleButton(
                icon: Icons.ios_share_rounded,
                onTap: () => showTrackShareSheet(context, report: report),
              ),
            ],
          ),
          TrackHero(
            report: report,
            onShare: () => showTrackShareSheet(context, report: report),
          ),
          const SizedBox(height: 12),
          _TrackMapCard(report: report),
          const SizedBox(height: 12),
          TrackProgressPanel(report: report),
          const SizedBox(height: 12),
          TrackSectionTitle(
            eyebrow: 'What happens next',
            title: 'The team responding',
            subtitle: 'Sample dispatch. No real team is contacted.',
          ),
          TrackOfficePanel(
            report: report,
            offices: offices,
            onOpen: () =>
                showTrackOfficeSheet(context, report: report, offices: offices),
          ),
          const SizedBox(height: 16),
          TrackSectionTitle(
            eyebrow: 'Activity',
            title: 'Updates',
            subtitle: 'Short, factual, and safe to share.',
            trailing: EcPressable(
              onTap: () => _addUpdate(context, state),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: EcColors.mint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.add_comment_rounded,
                      size: 10,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Add',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.emerald700,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TrackUpdatesPanel(
            report: report,
            onAdd: () => _addUpdate(context, state),
          ),
          const SizedBox(height: 12),
          const TrackFooter(),
          if (!done) ...[
            const SizedBox(height: 12),
            EcPressable(
              onTap: () => _cancel(context, state),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: EcColors.sosSoft,
                  borderRadius: BorderRadius.circular(EcRadius.sm),
                  border: Border.all(color: EcColors.sosLine),
                ),
                child: Center(
                  child: Text(
                    'Cancel this request',
                    style: EcTheme.label.copyWith(
                      fontSize: 10.5,
                      color: EcColors.sosDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Future<void> _addUpdate(BuildContext context, EcAppState state) async {
    final text = await showAddUpdateSheet(context, report: report);
    if (text == null || text.isEmpty) return;
    state.addUpdate(report, text);
    if (context.mounted) ecSnack(context, 'Update added to this request.');
  }

  Future<void> _cancel(BuildContext context, EcAppState state) async {
    final reason = await showTrackCancelSheet(context, report: report);
    if (reason == null) return;
    state.cancelReport(report, reason);
    if (context.mounted) {
      ecSnack(context, 'Report cancelled: $reason');
      Navigator.of(context).maybePop();
    }
  }
}

class TrackBottomBar extends StatelessWidget {
  const TrackBottomBar({
    super.key,
    required this.done,
    required this.onUpdate,
    required this.onCall,
  });

  final bool done;
  final VoidCallback onUpdate;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        border: const Border(top: BorderSide(color: EcColors.hairline)),
        boxShadow: EcShadows.floatNav,
      ),
      child: Row(
        children: [
          Expanded(
            child: EcSheenButton(
              label: done ? 'Request closed' : 'Add update',
              icon: done ? Icons.check_rounded : Icons.add_comment_rounded,
              onPressed: done ? null : onUpdate,
              tone: EcButtonTone.ghost,
              height: 50,
            ),
          ),
          const SizedBox(width: 9),
          EcSheenButton(
            label: '911',
            icon: Icons.call_rounded,
            tone: EcButtonTone.danger,
            height: 50,
            expand: false,
            onPressed: onCall,
          ),
        ],
      ),
    );
  }
}

class _TrackMapCard extends StatelessWidget {
  const _TrackMapCard({required this.report});

  final EcReport report;

  @override
  Widget build(BuildContext context) {
    final assigned =
        report.acknowledged && report.status != EcReportStatus.resolved;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_rounded,
                size: 14,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'LIVE LOCATION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    assigned ? 'AMBULANCE ASSIGNED' : 'WAITING FOR EMS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: EcColors.emerald800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 190,
            child: EcMapboxView(
              center: const EcMapLatLng(9.1224, 125.5347),
              zoom: 13.6,
              markerLabel: assigned ? 'Ambulance · 2.1 km' : 'Your location',
              markerColor: assigned ? EcColors.emerald700 : EcColors.sos,
              radius: EcRadius.sm,
              fallback: const CustomPaint(
                painter: _TrackMapPainter(),
                child: SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.emergency_rounded,
                size: 13,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  assigned
                      ? 'Ambulance 2.1 km away · ETA 6 min'
                      : 'Request sent · waiting for the nearest EMS team',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: EcColors.inkSoft,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Cabadbaran District Hospital',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrackMapPainter extends CustomPainter {
  const _TrackMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2FAF4), Color(0xFFE3F3E9)],
        ).createShader(Offset.zero & size),
    );

    final block = Paint()..color = const Color(0xFFD9EEE2);
    for (final rect in <Rect>[
      Rect.fromLTWH(w * .06, h * .12, w * .24, h * .20),
      Rect.fromLTWH(w * .38, h * .08, w * .20, h * .18),
      Rect.fromLTWH(w * .66, h * .14, w * .22, h * .22),
      Rect.fromLTWH(w * .10, h * .46, w * .22, h * .18),
      Rect.fromLTWH(w * .40, h * .44, w * .24, h * .20),
      Rect.fromLTWH(w * .70, h * .46, w * .20, h * .18),
      Rect.fromLTWH(w * .08, h * .72, w * .26, h * .18),
      Rect.fromLTWH(w * .42, h * .74, w * .22, h * .16),
      Rect.fromLTWH(w * .70, h * .72, w * .20, h * .18),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        block,
      );
    }

    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    void line(double x1, double y1, double x2, double y2, double width) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        road..strokeWidth = width,
      );
    }

    line(0, .34, 1, .34, 9);
    line(0, .64, 1, .64, 7);
    line(.32, 0, .32, 1, 7);
    line(.62, 0, .62, 1, 9);

    final river = Path()
      ..moveTo(-8, h * .86)
      ..cubicTo(w * .28, h * .70, w * .52, h * .96, w * .80, h * .76)
      ..cubicTo(w * .90, h * .70, w + 8, h * .80, w + 8, h * .80);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..color = const Color(0xFFBDE5F4).withValues(alpha: .72),
    );

    final start = Offset(w * .18, h * .76);
    final control = Offset(w * .44, h * .30);
    final end = Offset(w * .82, h * .24);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = EcColors.emerald600.withValues(alpha: .30),
    );
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = EcColors.emerald600,
    );

    void pin(Offset at, Color color, IconData icon) {
      canvas.drawCircle(at, 12, Paint()..color = Colors.white);
      canvas.drawCircle(at, 10, Paint()..color = color);
      final painter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            fontSize: 11,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(at.dx - painter.width / 2, at.dy - painter.height / 2),
      );
    }

    pin(start, EcColors.sos, Icons.person_pin_circle_rounded);
    pin(end, EcColors.emerald700, Icons.local_hospital_rounded);
  }

  @override
  bool shouldRepaint(covariant _TrackMapPainter oldDelegate) => false;
}
