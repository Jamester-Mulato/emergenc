import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_widgets.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';

class FacilityFormDialog extends StatefulWidget {
  const FacilityFormDialog({super.key, this.existing});

  final LguFacility? existing;

  @override
  State<FacilityFormDialog> createState() => _FacilityFormDialogState();
}

class _FacilityFormDialogState extends State<FacilityFormDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _officialName;
  late final TextEditingController _commonName;
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _entranceLatitude;
  late final TextEditingController _entranceLongitude;
  late final TextEditingController _entranceNote;
  late final TextEditingController _hours;
  late final TextEditingController _contact;
  late final TextEditingController _description;
  late final TextEditingController _image;
  late final TextEditingController _emergency;
  late final TextEditingController _services;
  late String _type;
  late String _ownership;
  late List<LguSource> _sources;

  @override
  void initState() {
    super.initState();
    final f = widget.existing;
    _officialName = TextEditingController(text: f?.officialName ?? '');
    _commonName = TextEditingController(text: f?.commonName ?? '');
    _address = TextEditingController(text: f?.address ?? '');
    _latitude = TextEditingController(text: _number(f?.latitude));
    _longitude = TextEditingController(text: _number(f?.longitude));
    _entranceLatitude =
        TextEditingController(text: _number(f?.entranceLatitude));
    _entranceLongitude =
        TextEditingController(text: _number(f?.entranceLongitude));
    _entranceNote = TextEditingController(text: f?.entranceAccessNote ?? '');
    _hours = TextEditingController(text: f?.hoursSummary ?? '');
    _contact = TextEditingController(text: f?.mainContactNumber ?? '');
    _description = TextEditingController(text: f?.facilityDescription ?? '');
    _image = TextEditingController(text: f?.facilityImage ?? '');
    _emergency = TextEditingController(text: f?.emergencyAvailability ?? '');
    _services = TextEditingController(
      text: (f?.availableServices ?? const [])
          .map((s) => '${s.name} | ${s.availability} | ${s.note}')
          .join('\n'),
    );
    _type = f?.facilityType ?? 'hospital';
    _ownership = f?.ownership ?? 'unknown';
    _sources = List<LguSource>.of(f?.sources ?? const []);
  }

  @override
  void dispose() {
    for (final controller in [
      _officialName,
      _commonName,
      _address,
      _latitude,
      _longitude,
      _entranceLatitude,
      _entranceLongitude,
      _entranceNote,
      _hours,
      _contact,
      _description,
      _image,
      _emergency,
      _services,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _number(double? value) => value == null ? '' : '$value';

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final controller = LguScope.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 820),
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
                          existing == null ? 'Add facility' : 'Edit facility',
                          style: EcTheme.h2,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          existing == null
                              ? 'New records start as discovered and unpublished.'
                              : 'Save one field at a time. The published snapshot is preserved until re-publication.',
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
                          label: 'Official name *',
                          controller: _officialName,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Official name is required.'
                              : null,
                        ),
                        LguField(
                          label: 'Common name',
                          controller: _commonName,
                        ),
                      ),
                      _row(
                        LguDropdown(
                          label: 'Facility type *',
                          value: _type,
                          items: facilityTypes,
                          onChanged: (v) => setState(() => _type = v ?? _type),
                        ),
                        LguDropdown(
                          label: 'Ownership *',
                          value: _ownership,
                          items: ownershipTypes,
                          onChanged: (v) =>
                              setState(() => _ownership = v ?? _ownership),
                        ),
                      ),
                      LguField(
                        label: 'Address *',
                        controller: _address,
                        maxLines: 2,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Address is required.'
                            : null,
                      ),
                      _row(
                        LguField(
                          label: 'Latitude',
                          controller: _latitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (v) => _coordinate(v, 90, 'latitude'),
                        ),
                        LguField(
                          label: 'Longitude',
                          controller: _longitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (v) => _coordinate(v, 180, 'longitude'),
                        ),
                      ),
                      _row(
                        LguField(
                          label: 'Entrance latitude',
                          controller: _entranceLatitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (v) => _coordinate(v, 90, 'entrance latitude'),
                        ),
                        LguField(
                          label: 'Entrance longitude',
                          controller: _entranceLongitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (v) => _coordinate(v, 180, 'entrance longitude'),
                        ),
                      ),
                      LguField(
                        label: 'Entrance access note',
                        controller: _entranceNote,
                        maxLines: 2,
                        hint: 'Which gate or door should a patient use?',
                      ),
                      _row(
                        LguField(
                          label: 'Hours summary',
                          controller: _hours,
                          hint: 'e.g. ER 24/7 · OPD Mon–Fri 8:00–17:00',
                        ),
                        LguField(
                          label: 'Main contact number',
                          controller: _contact,
                          hint: 'Leave blank if not verified',
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return null;
                            return RegExp(r'^[0-9+() .-]{7,24}$').hasMatch(value)
                                ? null
                                : 'Use digits, spaces, +, -, ( ) only.';
                          },
                        ),
                      ),
                      LguField(
                        label: 'Emergency availability',
                        controller: _emergency,
                        hint: 'e.g. 24/7 emergency room, no ER, on-call only',
                      ),
                      LguField(
                        label: 'Facility description',
                        controller: _description,
                        maxLines: 3,
                      ),
                      LguField(
                        label: 'Facility image URL',
                        controller: _image,
                        hint: 'https://… or a storage path; leave blank if none',
                      ),
                      LguField(
                        label: 'Available services',
                        controller: _services,
                        maxLines: 4,
                        hint:
                            'One per line: Service name | available|limited|unavailable|unknown | note',
                      ),
                      const SizedBox(height: 18),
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
                      const SizedBox(height: 8),
                      Text(
                        'Unknown stays unknown. Do not invent coordinates, '
                        'contacts, or service availability.',
                        style: EcTheme.tiny.copyWith(fontSize: 9.5),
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
                  if (existing != null)
                    Expanded(
                      child: Text(
                        'Last updated ${formatDateTime(existing.lastUpdatedAt)}',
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
                    label: controller.busy ? 'Saving…' : 'Save facility',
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

  String? _coordinate(String? value, double max, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null) return 'Enter a number.';
    if (parsed.abs() > max) return 'Out of range for $label.';
    return null;
  }

  Future<void> _addSource() async {
    final source = await showDialog<LguSource>(
      context: context,
      builder: (_) => const _SourceDialog(),
    );
    if (source != null) {
      setState(() => _sources.add(source));
    }
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final lat = double.tryParse(_latitude.text.trim());
    final lng = double.tryParse(_longitude.text.trim());
    final entranceLat = double.tryParse(_entranceLatitude.text.trim());
    final entranceLng = double.tryParse(_entranceLongitude.text.trim());
    if ((lat == null) != (lng == null)) {
      _snack('Enter both building coordinates or neither.');
      return;
    }
    if ((entranceLat == null) != (entranceLng == null)) {
      _snack('Enter both entrance coordinates or neither.');
      return;
    }
    final existing = widget.existing;
    final id = existing?.id ?? newLguId();
    final services = _parseServices(_services.text);
    final facility = LguFacility(
      id: id,
      officialName: _officialName.text.trim(),
      commonName: _commonName.text.trim(),
      facilityType: _type,
      ownership: _ownership,
      address: _address.text.trim(),
      latitude: lat,
      longitude: lng,
      entranceLatitude: entranceLat,
      entranceLongitude: entranceLng,
      entranceAccessNote: _entranceNote.text.trim(),
      hoursSummary: _hours.text.trim(),
      mainContactNumber: _contact.text.trim(),
      facilityDescription: _description.text.trim(),
      facilityImage: _image.text.trim(),
      availableServices: services,
      emergencyAvailability: _emergency.text.trim(),
      verificationStatus: existing?.verificationStatus ?? VerificationStatus.discovered,
      verifiedBy: existing?.verifiedBy,
      verifiedAt: existing?.verifiedAt,
      publicationStatus: existing?.publicationStatus ?? PublicationStatus.unpublished,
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
            recordType: 'facility',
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
    Navigator.pop(context, facility);
  }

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

  List<LguService> _parseServices(String raw) {
    final result = <LguService>[];
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split('|').map((p) => p.trim()).toList();
      final name = parts.first;
      if (name.isEmpty) continue;
      final availability = parts.length > 1 ? parts[1] : 'unknown';
      final note = parts.length > 2 ? parts.sublist(2).join(' · ') : '';
      result.add(
        LguService(
          name: name,
          availability: const {
            'available',
            'limited',
            'unavailable',
            'unknown',
          }.contains(availability)
              ? availability
              : 'unknown',
          note: note,
        ),
      );
    }
    return result;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _SourceDialog extends StatefulWidget {
  const _SourceDialog();

  @override
  State<_SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<_SourceDialog> {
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
                recordType: 'facility',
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
