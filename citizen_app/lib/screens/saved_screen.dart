import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../design/ec_components.dart';
import '../design/ec_motion.dart';
import '../design/ec_icons.dart';
import '../design/ec_tokens.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.saved,
    required this.onOpenFacility,
    required this.onOpenProgramme,
  });

  final Set<String> saved;
  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Programme> onOpenProgramme;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool _programmes = false;

  @override
  Widget build(BuildContext context) {
    final facilities = CareData.publicFacilities
        .where((f) => widget.saved.contains(f.id))
        .toList(growable: false);
    final programmes = CareData.publicProgrammes
        .where((p) => widget.saved.contains(p.id))
        .toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EcRoundButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                    semanticLabel: 'Back',
                  ),
                  const Spacer(),
                  Text('SAVED', style: EcTheme.eyebrow),
                  const Spacer(),
                  const SizedBox(width: 32),
                ],
              ),
              const SizedBox(height: 14),
              Text('Saved for later', style: EcTheme.title),
              const SizedBox(height: 10),
              Row(
                children: [
                  _Tab(
                    label: 'Facilities',
                    active: !_programmes,
                    onTap: () => setState(() => _programmes = false),
                  ),
                  const SizedBox(width: 6),
                  _Tab(
                    label: 'Programmes',
                    active: _programmes,
                    onTap: () => setState(() => _programmes = true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!_programmes && facilities.isEmpty)
                const _Empty(label: 'No saved facilities yet.')
              else if (_programmes && programmes.isEmpty)
                const _Empty(label: 'No saved programmes yet.')
              else
                for (final facility in _programmes ? const <Facility>[] : facilities)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: EcCard(
                      onTap: () => widget.onOpenFacility(facility),
                      child: Row(
                        children: [
                          EcIconBubble(
                            icon: ecFacilityIcon(facility.type),
                            tone: facility.accent,
                            size: 38,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  facility.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.h3.copyWith(fontSize: 11),
                                ),
                                Text(
                                  '${facility.type} · ${facility.distance}',
                                  style: EcTheme.small.copyWith(fontSize: 8.5),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFFA7B7AD)),
                        ],
                      ),
                    ),
                  ),
              for (final programme in _programmes ? programmes : const <Programme>[])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: EcCard(
                    onTap: () => widget.onOpenProgramme(programme),
                    child: Row(
                      children: [
                        EcIconBubble(
                          icon: ecProgrammeIcon(programme.category),
                          tone: programme.categoryTone,
                          size: 38,
                          iconSize: 18,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                programme.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcTheme.h3.copyWith(fontSize: 11),
                              ),
                              Text(
                                programme.agency,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcTheme.small.copyWith(fontSize: 8.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFFA7B7AD)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: active ? EcColors.forest : const Color(0xB3FFFFFF),
          borderRadius: BorderRadius.circular(EcRadius.pill),
          border: Border.all(color: active ? EcColors.forest : EcColors.line),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: EcTheme.smallStrong.copyWith(
            fontSize: 8.5,
            color: active ? const Color(0xFFEAF6EE) : EcColors.ink2,
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Text(label, style: EcTheme.small),
    );
  }
}

