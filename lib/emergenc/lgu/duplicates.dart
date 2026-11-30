import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart';
import 'lgu_ui.dart';
import 'models/lgu_models.dart';

enum DuplicateDecision { openExisting, merge, saveAnyway, cancel }

class DuplicateChoice {
  const DuplicateChoice(this.decision, [this.match]);

  final DuplicateDecision decision;
  final DuplicateMatch? match;
}

Future<DuplicateChoice?> showDuplicateDialog(
  BuildContext context, {
  required String recordLabel,
  required List<DuplicateMatch> matches,
}) {
  return showDialog<DuplicateChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Possible duplicate $recordLabel'),
      content: SizedBox(
        width: 680,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Compare these existing records before adding another. Merging '
              'keeps the sources and history of both records.',
              style: EcTheme.small.copyWith(height: 1.45),
            ),
            const SizedBox(height: 12),
            for (final match in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: EcCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              match.name,
                              style: EcTheme.h3.copyWith(fontSize: 13),
                            ),
                          ),
                          EcPill(
                            label: '${(match.score * 100).round()}% match',
                            color: EcColors.amber800,
                            soft: EcColors.amberSoft,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(match.subtitle, style: EcTheme.small),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          verificationPill(match.verificationStatus),
                          publicationPill(match.publicationStatus),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => Navigator.pop(
                              context,
                              DuplicateChoice(
                                DuplicateDecision.openExisting,
                                match,
                              ),
                            ),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: const Text('Open existing'),
                          ),
                          const SizedBox(width: 6),
                          TextButton.icon(
                            onPressed: () => Navigator.pop(
                              context,
                              DuplicateChoice(DuplicateDecision.merge, match),
                            ),
                            icon: const Icon(Icons.merge_rounded, size: 15),
                            label: const Text('Save and merge'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              '“Save and merge” saves the new artifact first, then copies its '
              'non-empty fields and sources into the existing record. The source '
              'record is withdrawn, not deleted.',
              style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.4),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            const DuplicateChoice(DuplicateDecision.cancel),
          ),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            const DuplicateChoice(DuplicateDecision.saveAnyway),
          ),
          child: const Text('Save as separate record'),
        ),
      ],
    ),
  );
}

String sourceReliabilityLabel(String type) => switch (type) {
  'official_government_publication' => 'Official government publication',
  'government_agency_website' => 'Government agency website',
  'facility_publication' => 'Facility publication',
  'healthcare_organization' => 'Recognized healthcare organization',
  'credible_third_party' => 'Credible third-party source',
  _ => 'Other source',
};

int sourceReliabilityRank(String type) => switch (type) {
  'official_government_publication' => 1,
  'government_agency_website' => 2,
  'facility_publication' => 3,
  'healthcare_organization' => 4,
  'credible_third_party' => 5,
  _ => 6,
};

Color sourceReliabilityColor(String type) =>
    sourceReliabilityRank(type) <= 2
        ? EcColors.emerald700
        : sourceReliabilityRank(type) <= 4
            ? EcColors.blue800
            : EcColors.amber800;

Color sourceReliabilitySoft(String type) =>
    sourceReliabilityRank(type) <= 2
        ? EcColors.mint
        : sourceReliabilityRank(type) <= 4
            ? EcColors.blueSoft
            : EcColors.amberSoft;

Widget freshnessPill(Freshness freshness) => EcPill(
  label: freshness.label,
  color: switch (freshness) {
    Freshness.fresh => EcColors.emerald700,
    Freshness.dueSoon => EcColors.amber800,
    Freshness.overdue => EcColors.sos,
    Freshness.unknown => EcColors.muted,
  },
  soft: switch (freshness) {
    Freshness.fresh => EcColors.mint,
    Freshness.dueSoon => EcColors.amberSoft,
    Freshness.overdue => EcColors.sosSoft,
    Freshness.unknown => EcColors.canvasAlt,
  },
  icon: switch (freshness) {
    Freshness.fresh => Icons.check_circle_outline_rounded,
    Freshness.dueSoon => Icons.schedule_rounded,
    Freshness.overdue => Icons.warning_amber_rounded,
    Freshness.unknown => Icons.help_outline_rounded,
  },
);
