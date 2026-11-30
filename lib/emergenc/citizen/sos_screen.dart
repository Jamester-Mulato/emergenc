import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_section_title.dart';
import '../widgets/ec_widgets.dart' show showCall911Dialog, EcCard;
import 'care/care_data.dart';
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'sos/emergency_content.dart';
import 'sos/emergency_guidance_screen.dart';
import 'sos/emergency_media.dart';
import 'sos/emergency_video_player.dart';

/// SOS 911: a direct emergency-call action plus offline safety guidance.
/// It is not a report form, dispatch channel, or case tracker.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  @override
  void initState() {
    super.initState();
    if (!EmergencyMediaLibrary.loaded) {
      EmergencyMediaLibrary.load().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final facilities = CareData.emergencyFacilities;
    final er = facilities.isEmpty ? null : facilities.first;
    final visibleGuidance = EmergencyGuidanceLibrary.visible();
    final categories = visibleGuidance
        .where((item) => !item.isCpr)
        .toList(growable: false);
    final cpr = visibleGuidance.where((item) => item.isCpr).firstOrNull;
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SOS 911',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    EcPill(
                      label: 'OFFLINE GUIDANCE',
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      fontSize: 9.5,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _CallHero(onTap: () => showCall911Dialog(context)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EcColors.border),
                  ),
                  child: Text(
                    'Call 911 first. EmergenC does not receive the call, dispatch '
                    'anyone, or track a response. Written guidance below works '
                    'without internet.',
                    style: EcTheme.tiny.copyWith(fontSize: 10, height: 1.45),
                  ),
                ),
                if (er != null) ...[
                  const SizedBox(height: 14),
                  _NearestErCard(facility: er),
                ] else ...[
                  const SizedBox(height: 14),
                  EcCard(
                    padding: const EdgeInsets.all(13),
                    child: Text(
                      'No published emergency facility is available right now. '
                      'Call 911 and follow the dispatcher. ${CareData.dataLabel}.',
                      style: EcTheme.small.copyWith(height: 1.45),
                    ),
                  ),
                ],
                EcSectionTitle(
                  eyebrow: 'Emergency guidance',
                  title: 'What to do while help is coming',
                  subtitle:
                      'Ten emergencies and CPR. Each page has warning signs, '
                      'actions, what not to do, and what to tell responders.',
                ),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.25,
                  children: [
                    for (final guidance in categories)
                      _GuidanceTile(
                        guidance: guidance,
                        onTap: () => _openGuidance(context, guidance),
                      ),
                  ],
                ),
                if (categories.isEmpty)
                  _GuidancePendingState(),
                if (cpr != null) ...[
                  const SizedBox(height: 10),
                  _CprTile(
                    onTap: () => _openGuidance(context, cpr),
                  ),
                ],
                EcSectionTitle(
                  eyebrow: 'CPR and first aid videos',
                  title: 'Watch before you need it',
                  subtitle:
                      'Only verified, licensed videos are shown. Approved videos '
                      'can be kept on the device for offline playback.',
                ),
                if (!EmergencyMediaLibrary.loaded)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (EmergencyMediaLibrary.items.isEmpty)
                  _VideoEmptyState(
                    unavailable: EmergencyMediaLibrary.catalogueUnavailable,
                  )
                else
                  for (final media in EmergencyMediaLibrary.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _VideoTile(media: media),
                    ),
                const SizedBox(height: 14),
                EcCard(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Educational only. Video and written guidance do not replace '
                    'practical first-aid training. Follow the instructions of '
                    'emergency responders.',
                    style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openGuidance(BuildContext context, EmergencyGuidance guidance) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmergencyGuidanceScreen(guidance: guidance),
      ),
    );
  }
}

class _CallHero extends StatelessWidget {
  const _CallHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        child: Container(
          height: 188,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A0705), Color(0xFF6B1410)],
            ),
            borderRadius: BorderRadius.circular(EcRadius.xl),
            boxShadow: EcShadows.sosGlow,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .22),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.phone_in_talk_rounded,
                  size: 38,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'CALL 911',
                style: EcTheme.h2.copyWith(
                  color: Colors.white,
                  fontSize: 24,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'One tap opens your phone dialer after confirmation',
                style: EcTheme.tiny.copyWith(
                  color: Colors.white70,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearestErCard extends StatelessWidget {
  const _NearestErCard({required this.facility});

  final CareFacility facility;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: EcColors.sosSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.local_hospital_rounded,
              size: 19,
              color: EcColors.sos,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nearest published emergency facility',
                  style: EcTheme.tiny.copyWith(fontSize: 9),
                ),
                Text(
                  facility.name,
                  style: EcTheme.smallStrong.copyWith(fontSize: 12),
                ),
                Text(
                  '${facility.address} · ${facility.distanceLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
                Text(
                  [
                    CareData.dataLabel,
                    facility.verified ? 'LGU verified' : 'Not verified',
                    if (facility.lastVerifiedAt != null)
                      'last verified ${_date(facility.lastVerifiedAt!)}'
                    else
                      'last verified not published',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CareRouteScreen(facility: facility),
              ),
            ),
            child: const Text('Route'),
          ),
        ],
      ),
    );
  }
}

class _GuidanceTile extends StatelessWidget {
  const _GuidanceTile({required this.guidance, required this.onTap});

  final EmergencyGuidance guidance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: EcColors.hairline),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: guidance.soft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(guidance.icon, size: 17, color: guidance.color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  guidance.shortTitle,
                  maxLines: 2,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CprTile extends StatelessWidget {
  const _CprTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2A0705),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CPR — adult, child and infant',
                      style: EcTheme.smallStrong.copyWith(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Compressions, breaths, AED, and when to continue',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 9.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidancePendingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Text(
        'Emergency guidance is awaiting clinical approval in this release. '
        'Call 911 and follow the dispatcher. Do not rely on unreviewed draft text.',
        style: EcTheme.small.copyWith(height: 1.45, color: EcColors.amber800),
      ),
    );
  }
}

class _VideoEmptyState extends StatelessWidget {
  const _VideoEmptyState({this.unavailable = false});

  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unavailable
                ? 'Video catalogue unavailable offline'
                : 'No approved offline video published yet',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(
            unavailable
                ? 'Written guidance on this screen is bundled and works offline. '
                      'Reconnect to refresh the approved video catalogue.'
                : 'The written guidance on this screen is bundled and works offline. '
                      'An instructional video appears here only after the City Health '
                      'Office approves its source, accuracy, and offline licence.',
            style: EcTheme.small.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.media});

  final EmergencyMedia media;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EmergencyVideoPlayer(media: media),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: EcColors.blueSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.play_circle_outline_rounded,
              color: EcColors.blue800,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  media.title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 12),
                ),
                Text(
                  '${media.organization} · ${media.duration}',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 17,
            color: EcColors.mutedSoft,
          ),
        ],
      ),
    );
  }
}
