import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ec_emergency.dart';
import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_icons.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({
    super.key,
    required this.onClose,
    required this.onOpenGuidance,
    required this.onOpenRoute,
  });

  final VoidCallback onClose;
  final ValueChanged<Guidance> onOpenGuidance;
  final ValueChanged<Facility> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final er = CareData.facilityById('cdh');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: EcColors.canvas,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFDF3F2), EcColors.canvas],
              stops: [0, 0.34],
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, top + 8, 16, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      EcRoundButton(
                        icon: Icons.close_rounded,
                        onTap: onClose,
                        semanticLabel: 'Close SOS',
                      ),
                      const Spacer(),
                      EcPill(
                        label: 'Emergency',
                        tone: EcTone.red,
                        icon: Icons.warning_amber_rounded,
                      ),
                      const Spacer(),
                      const SizedBox(width: 32),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'CALL FIRST',
                    style: EcTheme.eyebrow.copyWith(color: EcColors.red),
                  ),
                  const SizedBox(height: 5),
                  Text('Emergency?', style: EcTheme.display),
                  Text('Call 911.', style: EcTheme.display.copyWith(color: EcColors.red)),
                  const SizedBox(height: 7),
                  Text(
                    'EmergenC does not receive the call, dispatch anyone, or '
                    'track a response. Call 911, then use the guidance below.',
                    style: EcTheme.body.copyWith(fontSize: 9.5, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  _Call911Button(onTap: () => confirmAndCall911(context)),
                  const SizedBox(height: 7),
                  Center(
                    child: Text(
                      'Opens your phone dialer after confirmation.',
                      style: EcTheme.small.copyWith(fontSize: 7.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  EcCard(
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Nearest published ER', style: EcTheme.h3.copyWith(fontSize: 11)),
                            ),
                            EcPill(label: er.distance, tone: EcTone.green, icon: Icons.near_me_rounded),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const EcIconBubble(
                              icon: Icons.local_hospital_rounded,
                              tone: EcTone.red,
                              size: 38,
                              iconSize: 18,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(er.name, style: EcTheme.smallStrong.copyWith(fontSize: 10)),
                                  Text(
                                    '${er.er} · ${er.address}',
                                    style: EcTheme.small.copyWith(fontSize: 8),
                                  ),
                                ],
                              ),
                            ),
                            EcRoundButton(
                              icon: Icons.directions_rounded,
                              onTap: () => onOpenRoute(er),
                              semanticLabel: 'Directions to ${er.name}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  EcSectionHeader(
                    title: 'Guided first aid',
                    trailing: 'Offline',
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 2.35,
                    children: [
                      for (final guidance in CareData.guidance)
                        _GuidanceTile(
                          guidance: guidance,
                          onTap: () => onOpenGuidance(guidance),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  EcCard(
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Approved video', style: EcTheme.h3.copyWith(fontSize: 11)),
                            ),
                            const EcPill(label: 'Offline ready', tone: EcTone.gray, icon: Icons.download_rounded),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'No approved offline video published yet. Written '
                          'guidance works without internet.',
                          style: EcTheme.small.copyWith(fontSize: 8, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Call911Button extends StatelessWidget {
  const _Call911Button({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        EcSosPulse(
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              color: EcColors.redSoft,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        EcPrimaryButton(
          label: 'Call 911 now',
          icon: Icons.call_rounded,
          tone: EcTone.red,
          height: 58,
          onTap: onTap,
        ),
      ],
    );
  }
}

class _GuidanceTile extends StatelessWidget {
  const _GuidanceTile({required this.guidance, required this.onTap});

  final Guidance guidance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      semanticLabel: guidance.title,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: EcColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EcColors.line),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: EcColors.redSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                ecGuidanceIcon(guidance.icon),
                size: 15,
                color: EcColors.red,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    guidance.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 8, height: 1.15),
                  ),
                  Text(
                    guidance.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.small.copyWith(fontSize: 6.8),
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

