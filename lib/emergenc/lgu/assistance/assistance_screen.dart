import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import '../duplicates.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';
import 'assistance_form.dart';

class AssistanceScreen extends StatefulWidget {
  const AssistanceScreen({super.key});

  @override
  State<AssistanceScreen> createState() => _AssistanceScreenState();
}

class _AssistanceScreenState extends State<AssistanceScreen> {
  final _search = TextEditingController();
  String _category = 'all';
  String _verification = 'all';
  String _publication = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final visible = _filter(controller.programmes);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Assistance', style: EcTheme.h2),
                        const SizedBox(height: 2),
                        Text(
                          '${visible.length} of ${controller.programmes.length} programmes · '
                          'discovered and published records are kept separate',
                          style: EcTheme.small,
                        ),
                      ],
                    ),
                  ),
                  EcButton(
                    label: 'Add programme',
                    icon: Icons.add_rounded,
                    height: 42,
                    expanded: false,
                    fontSize: 11.5,
                    onPressed: controller.busy
                        ? null
                        : () => _add(context, controller),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Assistance DeepSearch starts in Facilities. Artifacts arrive here '
                'unpublished for the City Health Officer to evaluate.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
              if (controller.assistanceDiscovery != null) ...[
                const SizedBox(height: 10),
                EcBanner(
                  kind: EcBannerKind.info,
                  icon: Icons.travel_explore_rounded,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'The latest Assistance DeepSearch returned '
                          '${controller.assistanceDiscovery!.artifacts.length} artifact(s). '
                          'Review each source before approving.',
                          style: EcTheme.small,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            controller.setSection(LguSection.facilities),
                        child: const Text('Search again'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 290,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: EcTheme.body.copyWith(fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: 'Search programme, agency, or category',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: EcColors.hairline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: EcColors.hairline),
                    ),
                  ),
                ),
              ),
              _dropdown(
                value: _category,
                items: {
                  'all': 'All categories',
                  for (final entry in assistanceCategories.entries)
                    entry.key: entry.value,
                },
                onChanged: (value) => setState(() => _category = value),
              ),
              _dropdown(
                value: _verification,
                items: {
                  'all': 'All verification',
                  for (final status in VerificationStatus.values)
                    status.code: status.label,
                },
                onChanged: (value) => setState(() => _verification = value),
              ),
              _dropdown(
                value: _publication,
                items: {
                  'all': 'All publication',
                  for (final status in PublicationStatus.values)
                    status.code: status.label,
                },
                onChanged: (value) => setState(() => _publication = value),
              ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const EcEmptyState(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'No assistance programmes match',
                  message:
                      'Adjust the filters, add a programme, or run Assistance DeepSearch from Facilities.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final programme = visible[index];
                    return _AssistanceRow(
                      programme: programme,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            _AssistanceOverlay(programmeId: programme.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String value,
    required Map<String, String> items,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 176,
      child: DropdownButtonFormField<String>(
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        onChanged: (next) => onChanged(next ?? value),
        style: EcTheme.body.copyWith(fontSize: 11.5),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: EcColors.hairline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: EcColors.hairline),
          ),
        ),
        items: [
          for (final entry in items.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
      ),
    );
  }

  List<LguProgramme> _filter(List<LguProgramme> source) {
    final needle = _search.text.trim().toLowerCase();
    return source.where((programme) {
      if (_category != 'all' &&
          programme.assistanceCategory != _category) {
        return false;
      }
      if (_verification != 'all' &&
          programme.verificationStatus.code != _verification) {
        return false;
      }
      if (_publication != 'all' &&
          programme.publicationStatus.code != _publication) {
        return false;
      }
      if (needle.isEmpty) return true;
      final haystack = [
        programme.programName,
        programme.issuingAgency,
        programme.description,
        programme.assistanceCategory,
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList(growable: false);
  }

  Future<void> _add(BuildContext context, LguController controller) async {
    final result = await showDialog<LguProgramme>(
      context: context,
      builder: (_) => const AssistanceFormDialog(),
    );
    if (result == null) return;
    try {
      var matches = const <DuplicateMatch>[];
      try {
        matches = await controller.findProgrammeDuplicates(result);
      } catch (_) {
        matches = const <DuplicateMatch>[];
      }
      if (matches.isNotEmpty) {
        if (!context.mounted) return;
        final choice = await showDuplicateDialog(
          context,
          recordLabel: 'assistance programme',
          matches: matches,
        );
        if (choice == null || choice.decision == DuplicateDecision.cancel) {
          return;
        }
        if (choice.decision == DuplicateDecision.openExisting) {
          if (context.mounted) _openOverlay(context, choice.match!.id);
          return;
        }
        if (choice.decision == DuplicateDecision.merge) {
          await controller.saveProgramme(result);
          await controller.mergeProgramme(result.id, choice.match!.id);
          if (context.mounted) _openOverlay(context, choice.match!.id);
          return;
        }
      }
      await controller.saveProgramme(result);
      if (context.mounted) _openOverlay(context, result.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(controller.error ?? 'Save failed.')),
        );
      }
    }
  }

  void _openOverlay(BuildContext context, String programmeId) {
    showDialog<void>(
      context: context,
      builder: (_) => _AssistanceOverlay(programmeId: programmeId),
    );
  }
}

class _AssistanceRow extends StatelessWidget {
  const _AssistanceRow({required this.programme, required this.onTap});

  final LguProgramme programme;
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: EcColors.hairline),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: EcColors.emerald50,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  size: 19,
                  color: EcColors.emerald700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      programme.programName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.h3.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${programme.issuingAgency} · '
                      '${assistanceCategories[programme.assistanceCategory] ?? programme.assistanceCategory}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        verificationPill(programme.verificationStatus),
                        publicationPill(programme.publicationStatus),
                        freshnessPill(programme.freshness),
                        if (programme.displayExpired)
                          const EcPill(
                            label: 'Expired deadline',
                            color: EcColors.sos,
                            soft: EcColors.sosSoft,
                          ),
                        EcPill(
                          label: 'Discovered ${formatDate(programme.retrievalDate)}',
                          color: EcColors.ink2,
                          soft: EcColors.canvasAlt,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatDate(programme.lastUpdatedAt),
                    style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: EcColors.muted2,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssistanceOverlay extends StatelessWidget {
  const _AssistanceOverlay({required this.programmeId});

  final String programmeId;

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final programme = controller.programme(programmeId);
    if (programme == null) {
      return const AlertDialog(content: Text('Programme not found.'));
    }
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 880),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 14, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(programme.programName, style: EcTheme.h2),
                        const SizedBox(height: 3),
                        Text(
                          '${programme.issuingAgency} · '
                          'Discovered ${formatDate(programme.retrievalDate)} · '
                          'Last updated ${formatDateTime(programme.lastUpdatedAt)}',
                          style: EcTheme.small,
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            verificationPill(programme.verificationStatus),
                            publicationPill(programme.publicationStatus),
                            freshnessPill(programme.freshness),
                            if (programme.requiresReverification)
                              const EcPill(
                                label: 'Re-verification required',
                                color: EcColors.amber800,
                                soft: EcColors.amberSoft,
                              ),
                            if (programme.displayExpired)
                              const EcPill(
                                label: 'Expired deadline',
                                color: EcColors.sos,
                                soft: EcColors.sosSoft,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _actions(context, controller, programme),
                    if (programme.rejectionReason.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      EcBanner(
                        kind: EcBannerKind.danger,
                        icon: Icons.report_gmailerrorred_rounded,
                        child: Text(
                          'Rejected: ${programme.rejectionReason}',
                          style: EcTheme.small,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _section(
                      'Programme information',
                      [
                        _field('Programme name', programme.programName),
                        _field('Issuing agency', programme.issuingAgency),
                        _field(
                          'Assistance category',
                          assistanceCategories[programme.assistanceCategory] ??
                              programme.assistanceCategory,
                        ),
                        _field('Description', programme.description),
                        _field(
                          'Eligible beneficiaries',
                          programme.eligibleBeneficiaries,
                        ),
                        _field(
                          'Eligibility conditions',
                          programme.eligibilityConditions,
                        ),
                        _field(
                          'Required documents',
                          programme.requiredDocuments.isEmpty
                              ? null
                              : programme.requiredDocuments.join('\n'),
                        ),
                        _field(
                          'Application procedure',
                          programme.applicationProcedure,
                        ),
                        _field('Benefit coverage', programme.benefitCoverage),
                        _field('Benefit amount', programme.benefitAmount),
                        _field(
                          'Geographic coverage',
                          programme.geographicCoverage,
                        ),
                        _field(
                          'Application deadline',
                          programme.applicationDeadline == null
                              ? null
                              : formatDate(programme.applicationDeadline),
                        ),
                        _field('Official contact', programme.officialContact),
                        _field('Retrieval date', formatDate(programme.retrievalDate)),
                        _field(
                          'Publication date',
                          programme.publicationDate == null
                              ? null
                              : formatDate(programme.publicationDate),
                        ),
                        _field(
                          'Last verified',
                          programme.verifiedAt == null
                              ? null
                              : formatDateTime(programme.verifiedAt),
                        ),
                        _field(
                          'Last updated',
                          formatDateTime(programme.lastUpdatedAt),
                        ),
                        _field(
                          'Last source retrieval',
                          programme.lastSourceRetrievedAt == null
                              ? null
                              : formatDate(programme.lastSourceRetrievedAt),
                        ),
                      ],
                    ),
                    _section(
                      'Sources and document links',
                      [
                        if (programme.sources.isEmpty)
                          Text(
                            'No source recorded. Do not approve without evidence.',
                            style: EcTheme.small.copyWith(color: EcColors.sos),
                          )
                        else
                          for (final source in ([...programme.sources]..sort(
                            (a, b) => sourceReliabilityRank(a.sourceType)
                                .compareTo(sourceReliabilityRank(b.sourceType)),
                          )))
                            _source(context, source),
                        const SizedBox(height: 6),
                        Text(
                          'Open the original website or document before deciding. '
                          'An AI summary is not proof.',
                          style: EcTheme.tiny.copyWith(fontSize: 9.5),
                        ),
                      ],
                    ),
                    if (programme.sourceConflicts.isNotEmpty ||
                        programme.discoveryMissingFields.isNotEmpty)
                      _section(
                        'Discovery notes',
                        [
                          if (programme.discoveryMissingFields.isNotEmpty) ...[
                            Text(
                              'Missing at discovery',
                              style: EcTheme.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 5,
                              runSpacing: 5,
                              children: [
                                for (final field
                                    in programme.discoveryMissingFields)
                                  EcPill(
                                    label: field,
                                    color: EcColors.amber800,
                                    soft: EcColors.amberSoft,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (programme.sourceConflicts.isNotEmpty) ...[
                            Text(
                              'Recorded source conflicts',
                              style: EcTheme.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            for (final conflict in programme.sourceConflicts)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${conflict.field}: '
                                  '${conflict.values.join('  ·  ')}',
                                  style: EcTheme.small,
                                ),
                              ),
                          ],
                        ],
                      ),
                    if (programme.missingFields.isNotEmpty)
                      _section(
                        'Missing or uncertain information',
                        [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final field in programme.missingFields)
                                EcPill(
                                  label: field,
                                  color: EcColors.amber800,
                                  soft: EcColors.amberSoft,
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Missing facts stay unknown. Do not invent amounts, '
                            'deadlines, or eligibility conditions.',
                            style: EcTheme.small,
                          ),
                        ],
                      ),
                    _section(
                      'Review history',
                      [
                        if (programme.history.isEmpty)
                          Text('No history yet.', style: EcTheme.small)
                        else
                          for (final entry in programme.history.reversed)
                            _history(entry),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'EmergenC publishes information only. It does not process applications.',
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                  ),
                  EcButton(
                    label: 'Close',
                    style: EcButtonStyle.secondary,
                    height: 42,
                    expanded: false,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actions(
    BuildContext context,
    LguController controller,
    LguProgramme programme,
  ) {
    final canSubmit =
        programme.verificationStatus == VerificationStatus.discovered ||
            programme.verificationStatus == VerificationStatus.needsReview;
    final canApprove =
        programme.verificationStatus == VerificationStatus.pendingVerification ||
            programme.verificationStatus == VerificationStatus.needsReview;
    final canReview =
        programme.verificationStatus == VerificationStatus.pendingVerification ||
            programme.verificationStatus == VerificationStatus.verified;
    final canReject =
        programme.verificationStatus == VerificationStatus.pendingVerification ||
            programme.verificationStatus == VerificationStatus.needsReview;
    final canReverify =
        programme.verificationStatus != VerificationStatus.discovered;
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
            onPressed: controller.busy
                ? null
                : () => _editProgramme(context, controller, programme),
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
                  : () => _review(
                      context,
                      controller,
                      programme.id,
                      ReviewAction.submit,
                    ),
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
                  : () => _review(
                      context,
                      controller,
                      programme.id,
                      ReviewAction.approve,
                    ),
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
                      programme.id,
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
                  : () => _reject(context, controller, programme.id),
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
                  : () => _review(
                      context,
                      controller,
                      programme.id,
                      ReviewAction.reverify,
                    ),
            ),
          if (programme.verificationStatus == VerificationStatus.verified &&
              !programme.requiresReverification)
            EcButton(
              label: programme.publicationStatus == PublicationStatus.published
                  ? 'Re-publish'
                  : 'Publish',
              icon: Icons.public_rounded,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy || programme.displayExpired
                  ? null
                  : () async {
                      try {
                        await controller.publishProgramme(programme.id);
                      } catch (_) {
                        if (context.mounted) _snack(context, controller.error);
                      }
                    },
            ),
          if (programme.publicationStatus == PublicationStatus.published)
            EcButton(
              label: 'Withdraw',
              icon: Icons.visibility_off_rounded,
              style: EcButtonStyle.dangerOutline,
              height: 40,
              expanded: false,
              fontSize: 11.5,
              onPressed: controller.busy
                  ? null
                  : () async {
                      final reason = await _reason(
                        context,
                        'Withdraw programme',
                      );
                      if (reason == null) return;
                      try {
                        await controller.withdrawProgramme(
                          programme.id,
                          reason: reason,
                        );
                      } catch (_) {
                        if (context.mounted) _snack(context, controller.error);
                      }
                    },
            ),
        ],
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

  Widget _field(String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 160,
              child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
            ),
            Expanded(
              child: Text(
                'Not published',
                style: EcTheme.body.copyWith(
                  fontSize: 11.5,
                  color: EcColors.amber800,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
          ),
          Expanded(
            child: Text(
              value,
              style: EcTheme.body.copyWith(fontSize: 11.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _source(BuildContext context, LguSource source) {
    return InkWell(
      onTap: () => openSourceUrl(context, source.url),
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
                    '${source.organization} · '
                    '${sourceReliabilityLabel(source.sourceType)} · '
                    '${source.url} · retrieved ${formatDate(source.retrievalDate)}',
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
    );
  }

  Widget _history(LguHistoryEntry entry) {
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
            child: Text(
              '${entry.action.replaceAll('_', ' ').toUpperCase()} · '
              '${formatDateTime(entry.createdAt)}'
              '${entry.remarks.trim().isEmpty ? '' : ' · ${entry.remarks}'}',
              style: EcTheme.tiny.copyWith(fontSize: 9.5),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _review(
    BuildContext context,
    LguController controller,
    String id,
    ReviewAction action,
  ) async {
    try {
      await controller.reviewProgramme(id, action);
    } catch (_) {
      if (context.mounted) _snack(context, controller.error);
    }
  }

  Future<void> _editProgramme(
    BuildContext context,
    LguController controller,
    LguProgramme programme,
  ) async {
    final result = await showDialog<LguProgramme>(
      context: context,
      builder: (_) => AssistanceFormDialog(existing: programme),
    );
    if (result == null) return;
    try {
      var matches = const <DuplicateMatch>[];
      try {
        matches = await controller.findProgrammeDuplicates(result);
      } catch (_) {
        matches = const <DuplicateMatch>[];
      }
      if (matches.isNotEmpty && context.mounted) {
        final choice = await showDuplicateDialog(
          context,
          recordLabel: 'assistance programme',
          matches: matches,
          editMode: true,
        );
        if (choice == null || choice.decision == DuplicateDecision.cancel) {
          return;
        }
        if (choice.decision == DuplicateDecision.openExisting) {
          if (context.mounted) Navigator.pop(context);
          return;
        }
        if (choice.decision == DuplicateDecision.merge) {
          await controller.saveProgramme(result);
          await controller.mergeProgramme(result.id, choice.match!.id);
          return;
        }
      }
      await controller.saveProgramme(result);
    } catch (_) {
      if (context.mounted) _snack(context, controller.error);
    }
  }

  Future<void> _reject(
    BuildContext context,
    LguController controller,
    String id,
  ) async {
    final reason = await _reason(context, 'Reject programme');
    if (reason == null) return;
    try {
      await controller.reviewProgramme(
        id,
        ReviewAction.reject,
        remarks: reason,
      );
    } catch (_) {
      if (context.mounted) _snack(context, controller.error);
    }
  }

  Future<String?> _reason(BuildContext context, String title) async {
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

  void _snack(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Action failed.')),
    );
  }
}
