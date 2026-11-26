import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'report_flow_models.dart';
import 'report_flow_widgets.dart';

class ReportWhatStep extends StatelessWidget {
  const ReportWhatStep({
    super.key,
    required this.cluster,
    required this.type,
    required this.onCluster,
    required this.onType,
  });

  final EcCluster cluster;
  final String type;
  final ValueChanged<EcCluster> onCluster;
  final ValueChanged<String> onType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionHeading(
          eyebrow: 'Step 1',
          title: 'What is happening?',
          subtitle: 'Choose the closest symptom. You can explain more next.',
          trailing: EcPill(
            label: cluster.shortLabel,
            color: cluster.color,
            soft: cluster.soft,
            icon: cluster.icon,
            fontSize: 10.5,
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.48,
          children: [
            for (final item in EcCluster.values)
              FlowClusterCard(
                cluster: item,
                selected: item == cluster,
                onTap: () => onCluster(item),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FlowSectionHeading(
          eyebrow: 'Symptom',
          title: 'Pick the closest symptom',
          subtitle: 'Plain words are enough.',
          bottom: 7,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in cluster.incidentTypes)
              EcChoiceChip(
                label: item,
                selected: type == item,
                onTap: () => onType(item),
              ),
          ],
        ),
        const SizedBox(height: 14),
        EcNotice(
          message:
              '${cluster.label} routes to ${cluster.primaryOffice}. '
              'Backup: ${cluster.backupOffice}.',
          icon: Icons.alt_route_rounded,
          color: cluster.color,
          soft: cluster.soft,
        ),
        const SizedBox(height: 10),
        FlowDemoNote(),
      ],
    );
  }
}

class ReportWhereStep extends StatelessWidget {
  const ReportWhereStep({
    super.key,
    required this.barangay,
    required this.landmark,
    required this.severity,
    required this.onBarangay,
    required this.onSeverity,
    required this.onPrivacy,
  });

  final String barangay;
  final TextEditingController landmark;
  final EcSeverity severity;
  final ValueChanged<String> onBarangay;
  final ValueChanged<EcSeverity> onSeverity;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final barangays = ReportFlowSample.barangayGroups.values
        .expand((items) => items)
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionHeading(
          eyebrow: 'Step 2',
          title: 'Where is it?',
          subtitle: 'A barangay and a nearby landmark are enough.',
          trailing: EcPill(
            label: 'AREA ONLY',
            color: EcColors.emerald900,
            soft: EcColors.lime,
            icon: Icons.visibility_off_rounded,
            fontSize: 10.5,
          ),
        ),
        EcMapPreview(
          height: 168,
          points: [EcMapPoint(x: 0.52, y: 0.52, color: EcColors.emerald700)],
          topLeft: const EcPill(
            label: 'APPROXIMATE',
            color: EcColors.emerald900,
            soft: EcColors.lime,
            fontSize: 10.5,
          ),
          topRight: EcPill(
            label: barangay,
            color: EcColors.emerald800,
            soft: EcColors.mint,
            fontSize: 10.5,
          ),
          bottomLeft: EcPressable(
            onTap: onPrivacy,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 10,
                    color: EcColors.emerald700,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Why area only?',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 13),
        FlowSectionHeading(
          eyebrow: 'Barangay',
          title: 'Pick the area',
          subtitle: 'Choose the closest. Exact address is not required.',
          bottom: 7,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in barangays)
              EcChoiceChip(
                label: item,
                selected: barangay == item,
                onTap: () => onBarangay(item),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: landmark,
          decoration: const InputDecoration(
            hintText: 'Landmark: covered court, school, bridge…',
            prefixIcon: Icon(Icons.place_outlined),
          ),
        ),
        const SizedBox(height: 16),
        FlowSectionHeading(
          eyebrow: 'Severity',
          title: 'How urgent is it?',
          subtitle: 'This helps the desk triage, not a diagnosis.',
          bottom: 7,
        ),
        for (final item in EcSeverity.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: FlowSeverityCard(
              severity: item,
              selected: severity == item,
              onTap: () => onSeverity(item),
            ),
          ),
        const SizedBox(height: 3),
        const EcNotice(
          message: 'Severity is a routing signal, not a medical judgment. If life is at risk, call 911.',
          icon: Icons.info_outline_rounded,
          color: EcColors.amber800,
          soft: EcColors.amberSoft,
        ),
        const SizedBox(height: 9),
        FlowDemoNote(
          message: 'The map is a sample. No exact coordinates are collected in this demo.',
        ),
      ],
    );
  }
}

class ReportDetailsStep extends StatelessWidget {
  const ReportDetailsStep({
    super.key,
    required this.note,
    required this.helpers,
    required this.anonymous,
    required this.shareLocation,
    required this.media,
    required this.onHelper,
    required this.onAnonymous,
    required this.onLocation,
    required this.onMedia,
  });

  final TextEditingController note;
  final Set<String> helpers;
  final bool anonymous;
  final bool shareLocation;
  final bool media;
  final ValueChanged<String> onHelper;
  final ValueChanged<bool> onAnonymous;
  final ValueChanged<bool> onLocation;
  final VoidCallback onMedia;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionHeading(
          eyebrow: 'Step 3',
          title: 'Add the details',
          subtitle: 'Only what you can safely share.',
        ),
        TextField(
          controller: note,
          minLines: 4,
          maxLines: 7,
          decoration: const InputDecoration(
            hintText: 'Example: Chest pain and cold sweat. The patient is awake and sitting.',
          ),
        ),
        const SizedBox(height: 16),
        FlowSectionHeading(
          eyebrow: 'Response needed',
          title: 'What should arrive?',
          subtitle: 'Choose any that apply.',
          bottom: 7,
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final helper in ReportFlowSample.helperDescriptions.keys)
              EcChoiceChip(
                label: helper,
                selected: helpers.contains(helper),
                onTap: () => onHelper(helper),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FlowSectionHeading(
          eyebrow: 'Photo',
          title: 'Add a photo (optional)',
          subtitle: 'One clear photo is enough. Stay back.',
          bottom: 7,
        ),
        EcPressable(
          onTap: onMedia,
          child: FlowMediaPreview(attached: media),
        ),
        const SizedBox(height: 16),
        FlowSectionHeading(
          eyebrow: 'Privacy',
          title: 'What you share',
          subtitle: 'These choices apply to this request only.',
          bottom: 7,
        ),
        EcPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: Column(
            children: [
              EcSettingRow(
                icon: Icons.visibility_off_rounded,
                title: 'Hide my name',
                subtitle: 'EMS sees the request, not your identity',
                trailing: Switch(value: anonymous, onChanged: onAnonymous),
              ),
              const EcSoftDivider(),
              EcSettingRow(
                icon: Icons.my_location_rounded,
                title: 'Share live location',
                subtitle: 'Only while this report is active',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                trailing: Switch(value: shareLocation, onChanged: onLocation),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FlowDemoNote(
          message: 'Demo only. Photos and notes stay on this phone and are never uploaded.',
        ),
      ],
    );
  }
}

class ReportReviewStep extends StatelessWidget {
  const ReportReviewStep({
    super.key,
    required this.report,
    required this.confirmed,
    required this.onConfirm,
    required this.onSafety,
  });

  final EcReport report;
  final bool confirmed;
  final VoidCallback onConfirm;
  final VoidCallback onSafety;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionHeading(
          eyebrow: 'Step 4',
          title: 'Review and send',
          subtitle: 'Check the routing before it leaves this phone.',
          trailing: EcPill(
            label: 'DRAFT',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            fontSize: 10.5,
          ),
        ),
        FlowReviewCard(report: report, onEdit: () {}),
        const SizedBox(height: 11),
        FlowPanel(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            children: [
              FlowReviewRow(
                icon: Icons.notes_rounded,
                label: 'Your note',
                value: report.note.trim().isEmpty
                    ? 'No note added'
                    : report.note.trim(),
              ),
              FlowReviewRow(
                icon: Icons.health_and_safety_rounded,
                label: 'Help needed',
                value: report.helperNeeded.isEmpty
                    ? 'Not specified'
                    : report.helperNeeded.join(' · '),
              ),
              FlowReviewRow(
                icon: Icons.visibility_off_rounded,
                label: 'Name',
                value: report.anonymous
                    ? 'Hidden (anonymous)'
                    : 'Shared with the desk',
              ),
              FlowReviewRow(
                icon: Icons.my_location_rounded,
                label: 'Live location',
                value: 'On while active',
              ),
              FlowReviewRow(
                icon: Icons.photo_library_rounded,
                label: 'Photos',
                value: report.mediaCount == 0
                    ? 'None'
                    : '${report.mediaCount} sample photos',
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        EcPressable(
          onTap: onConfirm,
          child: AnimatedContainer(
            duration: EcMotion.fast,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: confirmed ? EcColors.mint : EcColors.surface,
              borderRadius: BorderRadius.circular(EcRadius.md),
              border: Border.all(
                color: confirmed ? EcColors.emerald500 : EcColors.borderStrong,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: EcMotion.fast,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: confirmed ? EcColors.emerald600 : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: confirmed
                          ? EcColors.emerald600
                          : EcColors.mutedSoft,
                      width: 1.6,
                    ),
                  ),
                  child: confirmed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'I understand this is a demo, that 911 is the first line, '
                    'and that no real office receives this report.',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      height: 1.45,
                      color: EcColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 9),
        EcPressable(
          onTap: onSafety,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.amberSoft,
              borderRadius: BorderRadius.circular(EcRadius.md),
              border: Border.all(color: EcColors.amberLine),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: EcColors.amber800,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'If the situation changes, call 911 immediately. '
                    'You can add updates after sending.',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      height: 1.45,
                      color: EcColors.amber800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FlowDemoNote(),
      ],
    );
  }
}

class ReportSuccessSafety extends StatelessWidget {
  const ReportSuccessSafety({super.key, required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return FlowSafetyBanner(onCall: onCall);
  }
}

class ReportSuccessSteps extends StatelessWidget {
  const ReportSuccessSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowPanel(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Column(
        children: [
          for (var i = 0; i < ReportFlowSample.afterSendSteps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: i == 0 ? EcColors.mint : EcColors.surface2,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == 0 ? EcColors.emerald200 : EcColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: EcTheme.number.copyWith(
                          fontSize: 10.5,
                          color: i == 0
                              ? EcColors.emerald700
                              : EcColors.mutedSoft,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ReportFlowSample.afterSendSteps[i],
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ReportSuccessHeader extends StatelessWidget {
  const ReportSuccessHeader({super.key, required this.report});

  final EcReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: EcGradients.mint,
              border: Border.all(color: EcColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const EcLottie('check', size: 104),
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: EcColors.emerald600,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 25,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Report sent.',
          textAlign: TextAlign.center,
          style: EcTheme.display.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 5),
        Text(
          'A demo acknowledgment will appear on the tracking screen. '
          'In a live deployment, ${report.primary} would receive it now.',
          textAlign: TextAlign.center,
          style: EcTheme.body.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
