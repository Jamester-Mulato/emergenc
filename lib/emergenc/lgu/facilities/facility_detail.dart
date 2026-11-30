import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import '../duplicates.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';
import 'facility_form.dart';

class FacilityDetailPanel extends StatelessWidget {
  const FacilityDetailPanel({
    super.key,
    required this.facility,
    this.operatorMode = false,
  });

  final LguFacility facility;
  final bool operatorMode;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          if (facility.rejectionReason.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            EcBanner(
              kind: EcBannerKind.danger,
              icon: Icons.report_gmailerrorred_rounded,
              child: Text(
                'Rejected: ${facility.rejectionReason}',
                style: EcTheme.small,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _actions(context),
          const SizedBox(height: 14),
          _missing(context),
          _section(
            'Location',
            [
              _row('Address', facility.address.isEmpty ? 'Not published' : facility.address),
              _row(
                'Building coordinates',
                facility.latitude == null || facility.longitude == null
                    ? 'Not published'
                    : '${facility.latitude}, ${facility.longitude}',
              ),
              _row(
                'Entrance coordinates',
                facility.entranceLatitude == null ||
                        facility.entranceLongitude == null
                    ? 'Not published — navigation uses the building point'
                    : '${facility.entranceLatitude}, ${facility.entranceLongitude}',
              ),
              _row(
                'Entrance access',
                facility.entranceAccessNote.isEmpty
                    ? 'Not published'
                    : facility.entranceAccessNote,
              ),
            ],
          ),
          _section(
            'Hours and contact',
            [
              _row(
                'Hours',
                facility.hoursSummary.isEmpty
                    ? 'Not published'
                    : facility.hoursSummary,
              ),
              _row(
                'Main contact',
                facility.mainContactNumber.isEmpty
                    ? 'Not published'
                    : facility.mainContactNumber,
              ),
              _row(
                'Emergency availability',
                facility.emergencyAvailability.isEmpty
                    ? 'Not published'
                    : facility.emergencyAvailability,
              ),
            ],
          ),
          _section(
            'Services',
            [
              if (facility.availableServices.isEmpty)
                Text('No service availability published.', style: EcTheme.small)
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final service in facility.availableServices)
                      EcPill(
                        label: '${service.name} · ${service.availability}',
                        color: service.availability == 'available'
                            ? EcColors.emerald700
                            : service.availability == 'unavailable'
                                ? EcColors.sos
                                : EcColors.amber800,
                        soft: service.availability == 'available'
                            ? EcColors.mint
                            : service.availability == 'unavailable'
                                ? EcColors.sosSoft
                                : EcColors.amberSoft,
                      ),
                  ],
                ),
            ],
          ),
          _section(
            'Description',
            [
              Text(
                facility.facilityDescription.isEmpty
                    ? 'No description published.'
                    : facility.facilityDescription,
                style: EcTheme.body.copyWith(height: 1.55),
              ),
            ],
          ),
          _section(
            'Supporting sources',
            [
              if (facility.sources.isEmpty)
                Text(
                  'No source recorded. Publication requires at least one source.',
                  style: EcTheme.small.copyWith(color: EcColors.amber800),
                )
              else
                for (final source in ([...facility.sources]..sort(
                  (a, b) => sourceReliabilityRank(a.sourceType)
                      .compareTo(sourceReliabilityRank(b.sourceType)),
                )))
                  _sourceRow(context, source),
            ],
          ),
          if (facility.sourceConflicts.isNotEmpty ||
              facility.discoveryMissingFields.isNotEmpty)
            _section(
              'Discovery notes',
              [
                if (facility.discoveryMissingFields.isNotEmpty) ...[
                  Text(
                    'Missing at discovery',
                    style: EcTheme.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final field in facility.discoveryMissingFields)
                        EcPill(
                          label: field,
                          color: EcColors.amber800,
                          soft: EcColors.amberSoft,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (facility.sourceConflicts.isNotEmpty) ...[
                  Text(
                    'Recorded source conflicts',
                    style: EcTheme.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  for (final conflict in facility.sourceConflicts)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${conflict.field}: ${conflict.values.join('  ·  ')}',
                        style: EcTheme.small,
                      ),
                    ),
                ],
              ],
            ),
          _section(
            'Verification history',
            [
              if (facility.history.isEmpty)
                Text('No history yet.', style: EcTheme.small)
              else
                for (final entry in facility.history.reversed)
                  _historyRow(entry),
            ],
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: EcColors.emerald50,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.local_hospital_rounded,
                  color: EcColors.emerald700,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility.officialName,
                      style: EcTheme.h2.copyWith(fontSize: 20),
                    ),
                    if (facility.commonName.trim().isNotEmpty)
                      Text(
                        'Also known as ${facility.commonName}',
                        style: EcTheme.small,
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        verificationPill(facility.verificationStatus),
                        publicationPill(facility.publicationStatus),
                        freshnessPill(facility.freshness),
                        if (facility.requiresReverification)
                          const EcPill(
                            label: 'Re-verification required',
                            color: EcColors.amber800,
                            soft: EcColors.amberSoft,
                          ),
                        EcPill(
                          label: facilityTypes[facility.facilityType] ??
                              facility.facilityType,
                          color: EcColors.ink2,
                          soft: EcColors.canvasAlt,
                        ),
                        EcPill(
                          label: ownershipTypes[facility.ownership] ??
                              facility.ownership,
                          color: EcColors.ink2,
                          soft: EcColors.canvasAlt,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 5,
            children: [
              _meta('Last verified', formatDate(facility.verifiedAt)),
              _meta('Last updated', formatDateTime(facility.lastUpdatedAt)),
              _meta(
                'Last source retrieval',
                formatDate(facility.lastSourceRetrievedAt),
              ),
              _meta('Published version', '${facility.publishedVersion}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meta(String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$label: ', style: EcTheme.tiny.copyWith(fontSize: 9.5)),
      Text(
        value,
        style: EcTheme.tiny.copyWith(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: EcColors.ink2,
        ),
      ),
    ],
  );

  Widget _actions(BuildContext context) {
    final controller = LguScope.of(context);
    if (operatorMode) {
      return EcCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Operator access updates hours, contact, services, entrance note '
                'and description. The CHO must verify the change.',
                style: EcTheme.small.copyWith(height: 1.45),
              ),
            ),
            const SizedBox(width: 12),
            EcButton(
              label: 'Submit update',
              icon: Icons.edit_note_rounded,
              height: 42,
              expanded: false,
              onPressed: controller.busy
                  ? null
                  : () => _operatorUpdate(context, controller),
            ),
          ],
        ),
      );
    }

    final canSubmit = facility.verificationStatus == VerificationStatus.discovered ||
        facility.verificationStatus == VerificationStatus.needsReview;
    final canApprove =
        facility.verificationStatus == VerificationStatus.pendingVerification ||
            facility.verificationStatus == VerificationStatus.needsReview;
    final canReview =
        facility.verificationStatus == VerificationStatus.pendingVerification ||
            facility.verificationStatus == VerificationStatus.verified;
    final canReject =
        facility.verificationStatus == VerificationStatus.pendingVerification ||
            facility.verificationStatus == VerificationStatus.needsReview;
    final canReverify = facility.verificationStatus !=
        VerificationStatus.discovered;

    return EcCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          EcButton(
            label: 'Edit',
            icon: Icons.edit_rounded,
            style: EcButtonStyle.secondary,
            height: 40,
            expanded: false,
            fontSize: 11.5,
            onPressed: controller.busy ? null : () => _edit(context, controller),
          ),
          if (canSubmit)
            EcButton(
              label: 'Submit for verification',
              icon: Icons.send_rounded,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _review(context, controller, ReviewAction.submit),
            ),
          if (canApprove)
            EcButton(
              label: 'Approve',
              icon: Icons.verified_rounded,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _review(context, controller, ReviewAction.approve),
            ),
          if (canReview)
            EcButton(
              label: 'Needs review',
              icon: Icons.rate_review_rounded,
              style: EcButtonStyle.secondary,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _review(
                      context,
                      controller,
                      ReviewAction.needsReview,
                    ),
            ),
          if (canReject)
            EcButton(
              label: 'Reject',
              icon: Icons.close_rounded,
              style: EcButtonStyle.dangerOutline,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _reject(context, controller),
            ),
          if (canReverify)
            EcButton(
              label: 'Re-verify',
              icon: Icons.autorenew_rounded,
              style: EcButtonStyle.soft,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _review(context, controller, ReviewAction.reverify),
            ),
          if (facility.verificationStatus == VerificationStatus.verified &&
              !facility.requiresReverification)
            EcButton(
              label: facility.publicationStatus == PublicationStatus.published
                  ? 'Re-publish'
                  : 'Publish',
              icon: Icons.public_rounded,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _publish(context, controller),
            ),
          if (facility.publicationStatus == PublicationStatus.published)
            EcButton(
              label: 'Withdraw',
              icon: Icons.visibility_off_rounded,
              style: EcButtonStyle.dangerOutline,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () => _withdraw(context, controller),
            ),
        ],
      ),
    );
  }

  Widget _missing(BuildContext context) {
    final missing = facility.missingFields;
    if (missing.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EcBanner(
        kind: EcBannerKind.warn,
        icon: Icons.help_outline_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Missing or unpublished information',
              style: EcTheme.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final field in missing)
                  EcPill(
                    label: field,
                    color: EcColors.amber800,
                    soft: EcColors.amberSoft,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EcCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: EcTheme.h3.copyWith(fontSize: 13)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 10)),
          ),
          Expanded(
            child: Text(
              value,
              style: EcTheme.body.copyWith(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceRow(BuildContext context, LguSource source) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => openSourceUrl(context, source.url),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              const Icon(
                Icons.open_in_new_rounded,
                size: 14,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.title,
                      style: EcTheme.body.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: EcColors.emerald800,
                      ),
                    ),
                    Text(
                      [
                        if (source.organization.isNotEmpty) source.organization,
                        sourceReliabilityLabel(source.sourceType),
                        source.url,
                        'retrieved ${formatDate(source.retrievalDate)}',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9),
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

  Widget _historyRow(LguHistoryEntry entry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(top: 5),
            decoration: const BoxDecoration(
              color: EcColors.emerald500,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.action.replaceAll('_', ' ').toUpperCase(),
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                  ),
                ),
                Text(
                  [
                    formatDateTime(entry.createdAt),
                    if (entry.remarks.trim().isNotEmpty) entry.remarks,
                  ].join(' · '),
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, LguController controller) async {
    final result = await showDialog<LguFacility>(
      context: context,
      builder: (_) => FacilityFormDialog(existing: facility),
    );
    if (result == null) return;
    try {
      var matches = const <DuplicateMatch>[];
      try {
        matches = await controller.findFacilityDuplicates(result);
      } catch (_) {
        matches = const <DuplicateMatch>[];
      }
      if (matches.isNotEmpty && context.mounted) {
        final choice = await showDuplicateDialog(
          context,
          recordLabel: 'facility',
          matches: matches,
          editMode: true,
        );
        if (choice == null || choice.decision == DuplicateDecision.cancel) {
          return;
        }
        if (!context.mounted) return;
        if (choice.decision == DuplicateDecision.openExisting) {
          _snack(
            context,
            'Open ${choice.match!.name} from the facility list to update it.',
          );
          return;
        }
        if (choice.decision == DuplicateDecision.merge) {
          await controller.saveFacility(result);
          await controller.mergeFacility(result.id, choice.match!.id);
          return;
        }
      }
      await controller.saveFacility(result);
    } catch (_) {
      if (context.mounted) _snack(context, controller.error ?? 'Save failed.');
    }
  }

  Future<void> _review(
    BuildContext context,
    LguController controller,
    ReviewAction action,
  ) async {
    try {
      await controller.reviewFacility(facility.id, action);
    } catch (_) {
      if (context.mounted) _snack(context, controller.error ?? 'Review failed.');
    }
  }

  Future<void> _reject(BuildContext context, LguController controller) async {
    final reason = await _reasonDialog(context, 'Reject facility');
    if (reason == null) return;
    try {
      await controller.reviewFacility(
        facility.id,
        ReviewAction.reject,
        remarks: reason,
      );
    } catch (_) {
      if (context.mounted) _snack(context, controller.error ?? 'Reject failed.');
    }
  }

  Future<void> _withdraw(BuildContext context, LguController controller) async {
    final reason = await _reasonDialog(context, 'Withdraw facility');
    if (reason == null) return;
    try {
      await controller.withdrawFacility(facility.id, reason: reason);
    } catch (_) {
      if (context.mounted) {
        _snack(context, controller.error ?? 'Withdraw failed.');
      }
    }
  }

  Future<void> _publish(BuildContext context, LguController controller) async {
    try {
      await controller.publishFacility(facility.id);
    } catch (_) {
      if (context.mounted) {
        _snack(context, controller.error ?? 'Publication failed.');
      }
    }
  }

  Future<void> _operatorUpdate(
    BuildContext context,
    LguController controller,
  ) async {
    final result = await showDialog<_OperatorUpdate>(
      context: context,
      builder: (_) => _OperatorUpdateDialog(facility: facility),
    );
    if (result == null) return;
    try {
      await controller.operatorSubmitFacilityUpdate(
        facilityId: facility.id,
        hoursSummary: result.hours,
        mainContactNumber: result.contact,
        emergencyAvailability: result.emergency,
        entranceAccessNote: result.entranceNote,
        facilityDescription: result.description,
        availableServices: result.services,
      );
    } catch (_) {
      if (context.mounted) {
        _snack(context, controller.error ?? 'Update failed.');
      }
    }
  }

  Future<String?> _reasonDialog(BuildContext context, String title) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason (required)',
            hintText: 'Explain the decision for the audit history.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isEmpty) return;
              Navigator.pop(context, value);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _OperatorUpdate {
  const _OperatorUpdate({
    this.hours,
    this.contact,
    this.emergency,
    this.entranceNote,
    this.description,
    this.services,
  });

  final String? hours;
  final String? contact;
  final String? emergency;
  final String? entranceNote;
  final String? description;
  final List<LguService>? services;
}

class _OperatorUpdateDialog extends StatefulWidget {
  const _OperatorUpdateDialog({required this.facility});

  final LguFacility facility;

  @override
  State<_OperatorUpdateDialog> createState() => _OperatorUpdateDialogState();
}

class _OperatorUpdateDialogState extends State<_OperatorUpdateDialog> {
  late final TextEditingController _hours;
  late final TextEditingController _contact;
  late final TextEditingController _emergency;
  late final TextEditingController _entrance;
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    _hours = TextEditingController(text: widget.facility.hoursSummary);
    _contact = TextEditingController(text: widget.facility.mainContactNumber);
    _emergency =
        TextEditingController(text: widget.facility.emergencyAvailability);
    _entrance =
        TextEditingController(text: widget.facility.entranceAccessNote);
    _description =
        TextEditingController(text: widget.facility.facilityDescription);
  }

  @override
  void dispose() {
    _hours.dispose();
    _contact.dispose();
    _emergency.dispose();
    _entrance.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Submit operational update'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'This returns the facility to pending verification. The CHO '
                'controls publication.',
                style: EcTheme.small,
              ),
              LguField(label: 'Hours summary', controller: _hours),
              LguField(
                label: 'Main contact number',
                controller: _contact,
                validator: null,
              ),
              LguField(
                label: 'Emergency availability',
                controller: _emergency,
              ),
              LguField(
                label: 'Entrance access note',
                controller: _entrance,
                maxLines: 2,
              ),
              LguField(
                label: 'Facility description',
                controller: _description,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _OperatorUpdate(
              hours: _hours.text.trim(),
              contact: _contact.text.trim(),
              emergency: _emergency.text.trim(),
              entranceNote: _entrance.text.trim(),
              description: _description.text.trim(),
              services: widget.facility.availableServices,
            ),
          ),
          child: const Text('Submit update'),
        ),
      ],
    );
  }
}
