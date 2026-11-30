import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import '../assistance/assistance_form.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';
import 'facility_form.dart';

Future<void> showFacilityDeepSearch(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _DeepSearchDialog(kind: 'facility'),
  );
}

Future<void> showAssistanceDeepSearch(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _DeepSearchDialog(kind: 'assistance'),
  );
}

class _DeepSearchDialog extends StatefulWidget {
  const _DeepSearchDialog({required this.kind});

  final String kind;

  @override
  State<_DeepSearchDialog> createState() => _DeepSearchDialogState();
}

class _DeepSearchDialogState extends State<_DeepSearchDialog> {
  late final TextEditingController _query;
  final _location = TextEditingController(text: 'Cabadbaran City');

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(
      text: widget.kind == 'assistance'
          ? 'medical financial assistance'
          : 'hospital health center',
    );
  }

  @override
  void dispose() {
    _query.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final controller = LguScope.of(context);
    if (widget.kind == 'assistance') {
      await controller.runAssistanceSearch(_query.text, _location.text);
    } else {
      await controller.runFacilitySearch(_query.text, _location.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final result = widget.kind == 'assistance'
        ? controller.assistanceDiscovery
        : controller.facilityDiscovery;
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 860),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.kind == 'assistance'
                              ? 'Assistance DeepSearch'
                              : 'Facility DeepSearch',
                          style: EcTheme.h2,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Discover, inspect sources, and save unpublished artifacts for review. '
                          'DeepSearch never approves or publishes.',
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
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 3,
                    child: LguField(
                      label: 'Search query',
                      controller: _query,
                      hint: widget.kind == 'assistance'
                          ? 'medical assistance, dialysis, PhilHealth…'
                          : 'hospital, health center, laboratory…',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: LguField(
                      label: 'Location',
                      controller: _location,
                    ),
                  ),
                  const SizedBox(width: 10),
                  EcButton(
                    label: controller.searching ? 'Searching…' : 'Run discovery',
                    icon: Icons.travel_explore_rounded,
                    height: 44,
                    expanded: false,
                    onPressed: controller.searching ? null : _run,
                  ),
                ],
              ),
            ),
            if (controller.discoveryError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: EcBanner(
                  kind: EcBannerKind.warn,
                  icon: Icons.info_outline_rounded,
                  child: Text(controller.discoveryError!, style: EcTheme.small),
                ),
              ),
            if (result != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                child: Row(
                  children: [
                    EcPill(
                      label: result.providerLabel,
                      color: EcColors.blue800,
                      soft: EcColors.blueSoft,
                      icon: Icons.science_outlined,
                    ),
                    const SizedBox(width: 8),
                    EcPill(
                      label: '${result.artifacts.length} result(s)',
                      color: EcColors.ink2,
                      soft: EcColors.canvasAlt,
                    ),
                    const Spacer(),
                    Text(
                      'Retrieved ${formatDateTime(result.session.date)}',
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
            const Divider(height: 1),
            Expanded(
              child: result == null || result.artifacts.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.travel_explore_rounded,
                              size: 42,
                              color: EcColors.muted2,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              controller.searching
                                  ? 'Searching official and credible sources…'
                                  : 'Run a search to see discovered artifacts.',
                              style: EcTheme.body,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'No result is approved or published automatically.',
                              style: EcTheme.small,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(18),
                      itemCount: result.artifacts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final artifact = result.artifacts[index];
                        return _ArtifactCard(
                          artifact: artifact,
                          searchId: result.session.id,
                          assistance: widget.kind == 'assistance',
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtifactCard extends StatelessWidget {
  const _ArtifactCard({
    required this.artifact,
    required this.searchId,
    required this.assistance,
  });

  final DiscoveryArtifact artifact;
  final String searchId;
  final bool assistance;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(artifact.displayName, style: EcTheme.h3),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        EcPill(
                          label: assistance ? 'Assistance artifact' : 'Facility',
                          color: EcColors.blue800,
                          soft: EcColors.blueSoft,
                        ),
                        EcPill(
                          label: '${artifact.sources.length} source(s)',
                          color: EcColors.emerald700,
                          soft: EcColors.mint,
                        ),
                        if (artifact.missingFields.isNotEmpty)
                          EcPill(
                            label: '${artifact.missingFields.length} missing field(s)',
                            color: EcColors.amber800,
                            soft: EcColors.amberSoft,
                          ),
                        if (artifact.conflicts.isNotEmpty)
                          EcPill(
                            label: '${artifact.conflicts.length} conflict(s)',
                            color: EcColors.sos,
                            soft: EcColors.sosSoft,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              EcButton(
                label: 'Inspect',
                icon: Icons.manage_search_rounded,
                height: 38,
                expanded: false,
                fontSize: 11.5,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _ReviewArtifactDialog(
                    artifact: artifact,
                    searchId: searchId,
                    assistance: assistance,
                  ),
                ),
              ),
            ],
          ),
          if (artifact.fields['address'] != null ||
              artifact.fields['officialContact'] != null) ...[
            const SizedBox(height: 8),
            Text(
              '${artifact.fields['address'] ?? artifact.fields['officialContact'] ?? ''}',
              style: EcTheme.small,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewArtifactDialog extends StatelessWidget {
  const _ReviewArtifactDialog({
    required this.artifact,
    required this.searchId,
    required this.assistance,
  });

  final DiscoveryArtifact artifact;
  final String searchId;
  final bool assistance;

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final duplicates = assistance
        ? controller.programmes
              .where(
                (p) =>
                    artifact.duplicateCandidateIds.contains(p.id) ||
                    p.programName.toLowerCase() ==
                        artifact.displayName.toLowerCase(),
              )
              .toList()
        : controller.facilities
              .where(
                (f) =>
                    artifact.duplicateCandidateIds.contains(f.id) ||
                    f.officialName.toLowerCase() ==
                        artifact.displayName.toLowerCase(),
              )
              .toList();

    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 860),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(artifact.displayName, style: EcTheme.h2),
                        const SizedBox(height: 3),
                        Text(
                          'Retrieved ${formatDate(artifact.retrievalDate)} · '
                          'Source inspection required before saving.',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _section(
                      'Retrieved information',
                      [
                        for (final entry in artifact.fields.entries)
                          _field(entry.key, entry.value),
                        _field('Retrieval date', formatDate(artifact.retrievalDate)),
                      ],
                    ),
                    _section(
                      'Supporting sources',
                      [
                        if (artifact.sources.isEmpty)
                          Text(
                            'No source returned. Do not save this artifact.',
                            style: EcTheme.small.copyWith(color: EcColors.sos),
                          )
                        else
                          for (final source in artifact.sources)
                            _source(context, source),
                      ],
                    ),
                    if (artifact.missingFields.isNotEmpty)
                      _section(
                        'Missing information',
                        [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final field in artifact.missingFields)
                                EcPill(
                                  label: field,
                                  color: EcColors.amber800,
                                  soft: EcColors.amberSoft,
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Missing fields stay unknown. Do not invent them.',
                            style: EcTheme.small,
                          ),
                        ],
                      ),
                    if (artifact.conflicts.isNotEmpty)
                      _section(
                        'Conflicting information',
                        [
                          for (final conflict in artifact.conflicts)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    conflict.field,
                                    style: EcTheme.body.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    conflict.values.join('  ·  '),
                                    style: EcTheme.small,
                                  ),
                                  Text(
                                    conflict.sourceUrls.join(' · '),
                                    style: EcTheme.tiny.copyWith(fontSize: 9),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    _section(
                      'Possible duplicates',
                      [
                        if (duplicates.isEmpty)
                          Text(
                            'No existing record matched by name or id. Still compare addresses before publishing.',
                            style: EcTheme.small,
                          )
                        else
                          for (final duplicate in duplicates)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: EcCard(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.copy_all_rounded,
                                      size: 15,
                                      color: EcColors.amber800,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        assistance
                                            ? (duplicate as LguProgramme)
                                                .programName
                                            : (duplicate as LguFacility)
                                                .officialName,
                                        style: EcTheme.body.copyWith(
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                    EcPill(
                                      label: 'Existing',
                                      color: EcColors.ink2,
                                      soft: EcColors.canvasAlt,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        const SizedBox(height: 6),
                        Text(
                          'Saving as pending does not merge records. Compare and '
                          'update the existing record where appropriate.',
                          style: EcTheme.small,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'DeepSearch never approves. The artifact will be discovered '
                      'and unpublished.',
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
                  const SizedBox(width: 8),
                  EcButton(
                    label: 'Save raw',
                    icon: Icons.save_alt_rounded,
                    style: EcButtonStyle.secondary,
                    height: 42,
                    expanded: false,
                    onPressed: controller.busy
                        ? null
                        : () => _saveRaw(context, controller),
                  ),
                  const SizedBox(width: 8),
                  EcButton(
                    label: 'Edit & save',
                    icon: Icons.edit_note_rounded,
                    height: 42,
                    expanded: false,
                    onPressed: controller.busy
                        ? null
                        : () => _editAndSave(context, controller),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveRaw(
    BuildContext context,
    LguController controller,
  ) async {
    try {
      await controller.saveDiscovery(artifact, searchId);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              assistance
                  ? 'Artifact saved in Assistance. Review it there.'
                  : 'Facility saved as discovered. Review it in Facilities.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(controller.error ?? 'Save failed.')),
        );
      }
    }
  }

  Future<void> _editAndSave(
    BuildContext context,
    LguController controller,
  ) async {
    if (assistance) {
      final draft = _draftProgramme();
      final edited = await showDialog<LguProgramme>(
        context: context,
        builder: (_) => AssistanceFormDialog(existing: draft),
      );
      if (edited == null) return;
      if (!context.mounted) return;
      await _saveEdited(
        context,
        controller,
        () => controller.saveProgramme(edited),
        'Assistance artifact saved in Assistance.',
      );
    } else {
      final draft = _draftFacility();
      final edited = await showDialog<LguFacility>(
        context: context,
        builder: (_) => FacilityFormDialog(existing: draft),
      );
      if (edited == null) return;
      if (!context.mounted) return;
      await _saveEdited(
        context,
        controller,
        () => controller.saveFacility(edited),
        'Facility saved as discovered. Review it in Facilities.',
      );
    }
  }

  Future<void> _saveEdited(
    BuildContext context,
    LguController controller,
    Future<void> Function() save,
    String message,
  ) async {
    try {
      await save();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(controller.error ?? 'Save failed.')),
        );
      }
    }
  }

  LguFacility _draftFacility() {
    final f = artifact.fields;
    final id = newLguId();
    final now = DateTime.now();
    return LguFacility(
      id: id,
      officialName: '${f['officialName'] ?? 'Unnamed facility'}',
      commonName: '${f['commonName'] ?? ''}',
      facilityType: '${f['facilityType'] ?? 'other'}',
      ownership: '${f['ownership'] ?? 'unknown'}',
      address: '${f['address'] ?? ''}',
      latitude: _double(f['latitude']),
      longitude: _double(f['longitude']),
      entranceLatitude: _double(f['entranceLatitude']),
      entranceLongitude: _double(f['entranceLongitude']),
      entranceAccessNote: '${f['entranceAccessNote'] ?? ''}',
      hoursSummary: '${f['hoursSummary'] ?? ''}',
      mainContactNumber: '${f['mainContactNumber'] ?? ''}',
      facilityDescription: '${f['facilityDescription'] ?? ''}',
      facilityImage: '${f['facilityImage'] ?? ''}',
      availableServices: _services(f['availableServices']),
      emergencyAvailability: '${f['emergencyAvailability'] ?? ''}',
      verificationStatus: VerificationStatus.discovered,
      publicationStatus: PublicationStatus.unpublished,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: artifact.retrievalDate ?? now,
      sources: _draftSources(id, 'facility'),
      sourceConflicts: artifact.conflicts,
      discoveryMissingFields: artifact.missingFields,
    );
  }

  LguProgramme _draftProgramme() {
    final f = artifact.fields;
    final id = newLguId();
    final now = DateTime.now();
    return LguProgramme(
      id: id,
      programName: '${f['programName'] ?? 'Untitled programme'}',
      issuingAgency: '${f['issuingAgency'] ?? ''}',
      assistanceCategory: '${f['assistanceCategory'] ?? 'other'}',
      description: '${f['description'] ?? ''}',
      eligibleBeneficiaries: '${f['eligibleBeneficiaries'] ?? ''}',
      eligibilityConditions: '${f['eligibilityConditions'] ?? ''}',
      requiredDocuments: _strings(f['requiredDocuments']),
      applicationProcedure: '${f['applicationProcedure'] ?? ''}',
      benefitCoverage: '${f['benefitCoverage'] ?? ''}',
      benefitAmount: f['benefitAmount'] as String?,
      geographicCoverage: '${f['geographicCoverage'] ?? ''}',
      applicationDeadline: _date(f['applicationDeadline']),
      officialContact: '${f['officialContact'] ?? ''}',
      retrievalDate: artifact.retrievalDate ?? now,
      verificationStatus: VerificationStatus.discovered,
      publicationStatus: PublicationStatus.unpublished,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: artifact.retrievalDate ?? now,
      sources: _draftSources(id, 'assistance'),
      sourceConflicts: artifact.conflicts,
      discoveryMissingFields: artifact.missingFields,
    );
  }

  List<LguSource> _draftSources(String recordId, String recordType) => [
    for (final source in artifact.sources)
      LguSource(
        id: newLguId(),
        relatedRecordId: recordId,
        recordType: recordType,
        title: source.title,
        url: source.url,
        organization: source.organization,
        sourceType: source.sourceType,
        publicationDate: source.publicationDate,
        retrievalDate: source.retrievalDate ?? artifact.retrievalDate,
        reliabilityNotes: source.reliabilityNotes,
      ),
  ];

  double? _double(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  DateTime? _date(Object? value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  List<String> _strings(Object? value) {
    if (value is List) return [for (final item in value) '$item'];
    return const [];
  }

  List<LguService> _services(Object? value) {
    if (value is List) {
      return [
        for (final item in value)
          if (item is Map)
            LguService(
              name: '${item['name'] ?? ''}',
              availability: '${item['availability'] ?? 'unknown'}',
              note: '${item['note'] ?? ''}',
            ),
      ];
    }
    return const [];
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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

  Widget _field(String key, Object? value) {
    if (value == null) return const SizedBox.shrink();
    final text = value is List ? value.join(', ') : '$value';
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              _label(key),
              style: EcTheme.tiny.copyWith(fontSize: 9.5),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: EcTheme.body.copyWith(fontSize: 11.5, height: 1.4),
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
                    '${source.organization} · ${source.url}',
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

  String _label(String key) {
    const labels = {
      'officialName': 'Official name',
      'commonName': 'Common name',
      'facilityType': 'Facility type',
      'ownership': 'Ownership',
      'address': 'Address',
      'latitude': 'Latitude',
      'longitude': 'Longitude',
      'entranceLatitude': 'Entrance latitude',
      'entranceLongitude': 'Entrance longitude',
      'entranceAccessNote': 'Entrance note',
      'hoursSummary': 'Hours',
      'mainContactNumber': 'Main contact',
      'facilityDescription': 'Description',
      'facilityImage': 'Image',
      'availableServices': 'Services',
      'emergencyAvailability': 'Emergency availability',
      'programName': 'Programme name',
      'issuingAgency': 'Issuing agency',
      'assistanceCategory': 'Category',
      'description': 'Description',
      'eligibleBeneficiaries': 'Eligible beneficiaries',
      'eligibilityConditions': 'Eligibility conditions',
      'requiredDocuments': 'Required documents',
      'applicationProcedure': 'Application procedure',
      'benefitCoverage': 'Benefit coverage',
      'benefitAmount': 'Benefit amount',
      'geographicCoverage': 'Geographic coverage',
      'applicationDeadline': 'Application deadline',
      'officialContact': 'Official contact',
    };
    return labels[key] ?? key;
  }
}
