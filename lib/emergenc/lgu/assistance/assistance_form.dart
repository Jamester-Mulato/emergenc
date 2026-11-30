import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_widgets.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';

class AssistanceFormDialog extends StatefulWidget {
  const AssistanceFormDialog({super.key, this.existing});

  final LguProgramme? existing;

  @override
  State<AssistanceFormDialog> createState() => _AssistanceFormDialogState();
}

class _AssistanceFormDialogState extends State<AssistanceFormDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _agency;
  late final TextEditingController _description;
  late final TextEditingController _eligible;
  late final TextEditingController _eligibility;
  late final TextEditingController _documents;
  late final TextEditingController _procedure;
  late final TextEditingController _coverage;
  late final TextEditingController _amount;
  late final TextEditingController _geographic;
  late final TextEditingController _deadline;
  late final TextEditingController _contact;
  late String _category;
  late List<LguSource> _sources;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.programName ?? '');
    _agency = TextEditingController(text: p?.issuingAgency ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _eligible = TextEditingController(text: p?.eligibleBeneficiaries ?? '');
    _eligibility = TextEditingController(text: p?.eligibilityConditions ?? '');
    _documents = TextEditingController(
      text: (p?.requiredDocuments ?? const []).join('\n'),
    );
    _procedure = TextEditingController(text: p?.applicationProcedure ?? '');
    _coverage = TextEditingController(text: p?.benefitCoverage ?? '');
    _amount = TextEditingController(text: p?.benefitAmount ?? '');
    _geographic = TextEditingController(text: p?.geographicCoverage ?? '');
    _deadline = TextEditingController(
      text: p?.applicationDeadline == null
          ? ''
          : formatDate(p!.applicationDeadline),
    );
    _contact = TextEditingController(text: p?.officialContact ?? '');
    _category = p?.assistanceCategory ?? 'medical_assistance';
    _sources = List<LguSource>.of(p?.sources ?? const []);
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _agency,
      _description,
      _eligible,
      _eligibility,
      _documents,
      _procedure,
      _coverage,
      _amount,
      _geographic,
      _deadline,
      _contact,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 14, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.existing == null
                              ? 'Add assistance programme'
                              : 'Edit assistance programme',
                          style: EcTheme.h2,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Leave a field blank when it is not officially published. '
                          'Unavailable information stays unknown.',
                          style: EcTheme.small,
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
              child: Form(
                key: _form,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _row(
                        LguField(
                          label: 'Programme name *',
                          controller: _name,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Programme name is required.'
                              : null,
                        ),
                        LguField(
                          label: 'Issuing agency *',
                          controller: _agency,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Issuing agency is required.'
                              : null,
                        ),
                      ),
                      LguDropdown(
                        label: 'Assistance category *',
                        value: _category,
                        items: assistanceCategories,
                        onChanged: (v) =>
                            setState(() => _category = v ?? _category),
                      ),
                      LguField(
                        label: 'Description *',
                        controller: _description,
                        maxLines: 3,
                        validator: _required,
                      ),
                      LguField(
                        label: 'Eligible beneficiaries *',
                        controller: _eligible,
                        maxLines: 2,
                        validator: _required,
                      ),
                      LguField(
                        label: 'Eligibility conditions',
                        controller: _eligibility,
                        maxLines: 2,
                      ),
                      LguField(
                        label: 'Required documents',
                        controller: _documents,
                        maxLines: 4,
                        hint: 'One document per line',
                      ),
                      LguField(
                        label: 'Application procedure *',
                        controller: _procedure,
                        maxLines: 3,
                        validator: _required,
                      ),
                      _row(
                        LguField(
                          label: 'Benefit coverage *',
                          controller: _coverage,
                          validator: _required,
                        ),
                        LguField(
                          label: 'Published amount (optional)',
                          controller: _amount,
                          hint: 'Only if officially published',
                        ),
                      ),
                      _row(
                        LguField(
                          label: 'Geographic coverage *',
                          controller: _geographic,
                          validator: _required,
                        ),
                        LguField(
                          label: 'Application deadline',
                          controller: _deadline,
                          hint: 'YYYY-MM-DD; leave blank if not published',
                          validator: _dateValidator,
                        ),
                      ),
                      LguField(
                        label: 'Official contact *',
                        controller: _contact,
                        validator: _required,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text('Supporting sources', style: EcTheme.h3),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _addSource,
                            icon: const Icon(Icons.add_link_rounded, size: 16),
                            label: const Text('Add source'),
                          ),
                        ],
                      ),
                      if (_sources.isEmpty)
                        Text(
                          'No source yet. Publication requires at least one source.',
                          style: EcTheme.small.copyWith(color: EcColors.amber800),
                        ),
                      for (final source in _sources)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: EcCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.link_rounded,
                                  size: 15,
                                  color: EcColors.emerald700,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        source.title,
                                        style: EcTheme.body.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        source.url,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: EcTheme.tiny.copyWith(
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove source',
                                  onPressed: () => setState(
                                    () => _sources.remove(source),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 17,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Row(
                children: [
                  if (widget.existing != null)
                    Expanded(
                      child: Text(
                        'Last updated ${formatDateTime(widget.existing!.lastUpdatedAt)}',
                        style: EcTheme.tiny.copyWith(fontSize: 9.5),
                      ),
                    )
                  else
                    const Spacer(),
                  EcButton(
                    label: 'Cancel',
                    style: EcButtonStyle.secondary,
                    height: 44,
                    expanded: false,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  EcButton(
                    label: controller.busy ? 'Saving…' : 'Save programme',
                    icon: Icons.save_rounded,
                    height: 44,
                    expanded: false,
                    onPressed: controller.busy ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Widget a, Widget b) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    ),
  );

  DateTime? _latestSourceDate(List<LguSource> sources) {
    DateTime? latest;
    for (final source in sources) {
      final value = source.retrievalDate;
      if (value != null && (latest == null || value.isAfter(latest))) {
        latest = value;
      }
    }
    return latest;
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required.' : null;

  String? _dateValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return DateTime.tryParse(text) == null
        ? 'Use YYYY-MM-DD or leave blank.'
        : null;
  }

  Future<void> _addSource() async {
    final source = await showDialog<LguSource>(
      context: context,
      builder: (_) => const _AssistanceSourceDialog(),
    );
    if (source != null) setState(() => _sources.add(source));
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final existing = widget.existing;
    final id = existing?.id ?? newLguId();
    final deadline = _deadline.text.trim().isEmpty
        ? null
        : DateTime.tryParse(_deadline.text.trim());
    final programme = LguProgramme(
      id: id,
      programName: _name.text.trim(),
      issuingAgency: _agency.text.trim(),
      assistanceCategory: _category,
      description: _description.text.trim(),
      eligibleBeneficiaries: _eligible.text.trim(),
      eligibilityConditions: _eligibility.text.trim(),
      requiredDocuments: _documents.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(),
      applicationProcedure: _procedure.text.trim(),
      benefitCoverage: _coverage.text.trim(),
      benefitAmount:
          _amount.text.trim().isEmpty ? null : _amount.text.trim(),
      geographicCoverage: _geographic.text.trim(),
      applicationDeadline: deadline,
      officialContact: _contact.text.trim(),
      retrievalDate: existing?.retrievalDate ?? DateTime.now(),
      verificationStatus:
          existing?.verificationStatus ?? VerificationStatus.discovered,
      verifiedBy: existing?.verifiedBy,
      verifiedAt: existing?.verifiedAt,
      publicationStatus:
          existing?.publicationStatus ?? PublicationStatus.unpublished,
      publishedBy: existing?.publishedBy,
      publishedAt: existing?.publishedAt,
      publishedVersion: existing?.publishedVersion ?? 0,
      publishedSnapshot: existing?.publishedSnapshot,
      rejectionReason: existing?.rejectionReason ?? '',
      sources: [
        for (final source in _sources)
          LguSource(
            id: source.id.isEmpty ? newLguId() : source.id,
            relatedRecordId: id,
            recordType: 'assistance',
            title: source.title,
            url: source.url,
            organization: source.organization,
            sourceType: source.sourceType,
            publicationDate: source.publicationDate,
            retrievalDate: source.retrievalDate ?? DateTime.now(),
            reliabilityNotes: source.reliabilityNotes,
          ),
      ],
      history: existing?.history ?? const [],
      nextReviewAt: existing?.nextReviewAt,
      lastSourceRetrievedAt:
          _latestSourceDate(_sources) ?? existing?.lastSourceRetrievedAt,
      sourceConflicts: existing?.sourceConflicts ?? const [],
      discoveryMissingFields: existing?.discoveryMissingFields ?? const [],
    );
    Navigator.pop(context, programme);
  }
}

class _AssistanceSourceDialog extends StatefulWidget {
  const _AssistanceSourceDialog();

  @override
  State<_AssistanceSourceDialog> createState() =>
      _AssistanceSourceDialogState();
}

class _AssistanceSourceDialogState extends State<_AssistanceSourceDialog> {
  final _title = TextEditingController();
  final _url = TextEditingController();
  final _organization = TextEditingController();
  String _type = 'government_agency_website';

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _organization.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add supporting source'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LguField(label: 'Source title *', controller: _title),
            LguField(
              label: 'Source URL *',
              controller: _url,
              hint: 'https://…',
            ),
            LguField(label: 'Issuing organization', controller: _organization),
            LguDropdown(
              label: 'Source type',
              value: _type,
              items: sourceTypes,
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final title = _title.text.trim();
            final url = _url.text.trim();
            final uri = Uri.tryParse(url);
            final scheme = uri?.scheme.toLowerCase();
            if (title.isEmpty ||
                uri == null ||
                (scheme != 'http' && scheme != 'https')) {
              return;
            }
            Navigator.pop(
              context,
              LguSource(
                id: newLguId(),
                relatedRecordId: '',
                recordType: 'assistance',
                title: title,
                url: url,
                organization: _organization.text.trim(),
                sourceType: _type,
                retrievalDate: DateTime.now(),
              ),
            );
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
