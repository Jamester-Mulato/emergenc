import 'dart:math';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart';
import 'models/lgu_models.dart';

Color verificationColor(VerificationStatus status) => switch (status) {
  VerificationStatus.discovered => EcColors.blue800,
  VerificationStatus.pendingVerification => EcColors.amber800,
  VerificationStatus.verified => EcColors.emerald700,
  VerificationStatus.needsReview => EcColors.amber800,
  VerificationStatus.rejected => EcColors.sos,
};

Color verificationSoft(VerificationStatus status) => switch (status) {
  VerificationStatus.discovered => EcColors.blueSoft,
  VerificationStatus.pendingVerification => EcColors.amberSoft,
  VerificationStatus.verified => EcColors.mint,
  VerificationStatus.needsReview => EcColors.amberSoft,
  VerificationStatus.rejected => EcColors.sosSoft,
};

Color publicationColor(PublicationStatus status) => switch (status) {
  PublicationStatus.unpublished => EcColors.muted,
  PublicationStatus.published => EcColors.emerald700,
  PublicationStatus.expired => EcColors.amber800,
  PublicationStatus.withdrawn => EcColors.sos,
};

Color publicationSoft(PublicationStatus status) => switch (status) {
  PublicationStatus.unpublished => EcColors.canvasAlt,
  PublicationStatus.published => EcColors.mint,
  PublicationStatus.expired => EcColors.amberSoft,
  PublicationStatus.withdrawn => EcColors.sosSoft,
};

Widget verificationPill(VerificationStatus status) => EcPill(
  label: status.label,
  color: verificationColor(status),
  soft: verificationSoft(status),
);

Widget publicationPill(PublicationStatus status) => EcPill(
  label: status.label,
  color: publicationColor(status),
  soft: publicationSoft(status),
);

String formatDate(DateTime? value) {
  if (value == null) return 'Not recorded';
  final local = value.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)}';
}

String formatDateTime(DateTime? value) {
  if (value == null) return 'Not recorded';
  final local = value.toLocal();
  return '${formatDate(local)} ${_two(local.hour)}:${_two(local.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');

Future<void> openSourceUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    _snack(context, 'This source link is not a valid URL.');
    return;
  }
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    _snack(context, 'Could not open $url');
  }
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

String newLguId() {
  final random = Random.secure();
  String hex(int length) => List.generate(
    length,
    (_) => random.nextInt(16).toRadixString(16),
  ).join();
  return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
}

class LguField extends StatelessWidget {
  const LguField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EcFieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: enabled,
          validator: validator,
          style: EcTheme.body.copyWith(fontSize: 12.5),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            filled: true,
            fillColor: EcColors.surface2,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: EcColors.emerald500, width: 1.3),
            ),
          ),
        ),
      ],
    );
  }
}

class LguDropdown extends StatelessWidget {
  const LguDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EcFieldLabel(label),
        DropdownButtonFormField<String>(
          key: ValueKey('$label-$value'),
          initialValue: items.containsKey(value) ? value : items.keys.first,
          isExpanded: true,
          onChanged: onChanged,
          style: EcTheme.body.copyWith(fontSize: 12.5),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: EcColors.surface2,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
          ),
          items: [
            for (final entry in items.entries)
              DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          ],
        ),
      ],
    );
  }
}

const facilityTypes = <String, String>{
  'hospital': 'Hospital',
  'district_hospital': 'District hospital',
  'provincial_hospital': 'Provincial hospital',
  'city_health_office': 'City health office',
  'rural_health_unit': 'Rural health unit',
  'birthing_home': 'Birthing home',
  'diagnostic_laboratory': 'Diagnostic laboratory',
  'pharmacy': 'Pharmacy',
  'dialysis_center': 'Dialysis center',
  'other': 'Other',
};

const ownershipTypes = <String, String>{
  'national_government': 'National government',
  'provincial_government': 'Provincial government',
  'city_government': 'City government',
  'municipal_government': 'Municipal government',
  'private': 'Private',
  'non_profit': 'Non-profit',
  'unknown': 'Unknown',
};

const assistanceCategories = <String, String>{
  'medical_assistance': 'Medical assistance',
  'financial_assistance': 'Financial assistance',
  'hospitalization': 'Hospitalization',
  'medicines': 'Medicines',
  'laboratory': 'Laboratory',
  'diagnostic': 'Diagnostic',
  'philhealth': 'PhilHealth',
  'dswd': 'DSWD',
  'doh': 'DOH',
  'provincial_government': 'Provincial government',
  'local_government': 'Local government',
  'other': 'Other',
};

const sourceTypes = <String, String>{
  'official_government_publication': 'Official government publication',
  'government_agency_website': 'Government agency website',
  'facility_publication': 'Facility publication',
  'healthcare_organization': 'Healthcare organization',
  'credible_third_party': 'Credible third party',
  'other': 'Other',
};
