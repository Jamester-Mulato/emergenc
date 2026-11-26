import 'package:flutter/material.dart';

import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'care_data.dart';
import 'care_models.dart';
import '../facility_screen.dart';

/// The full care directory behind "See all": every facility, searchable and
/// filterable, in the same EmergenC card language as the home deck.
class CareDirectoryScreen extends StatefulWidget {
  const CareDirectoryScreen({super.key});

  @override
  State<CareDirectoryScreen> createState() => _CareDirectoryScreenState();
}

class _CareDirectoryScreenState extends State<CareDirectoryScreen> {
  String _query = '';
  FacilityKind? _kind;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final q = _query.trim().toLowerCase();
    final facilities = CareData.facilities.where((facility) {
      if (_kind != null && facility.kind != _kind) return false;
      if (q.isEmpty) return true;
      return '${facility.name} ${facility.kind.label} ${facility.services.join(' ')}'
          .toLowerCase()
          .contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    EcPill(
                      label: '${facilities.length} shown',
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      fontSize: 10.5,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('CARE DIRECTORY', style: EcTheme.eyebrow),
                const SizedBox(height: 3),
                Text(
                  'All facilities',
                  style: EcTheme.h1.copyWith(fontSize: 30, letterSpacing: -.8),
                ),
                const SizedBox(height: 3),
                Text(
                  '${CareData.facilities.length} sample facilities · Cabadbaran City',
                  style: EcTheme.caption.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: EcColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: EcColors.emerald700,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: TextField(
                          onChanged: (value) => setState(() => _query = value),
                          style: EcTheme.small.copyWith(fontSize: 10.5),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: 'Search facility or service',
                            hintStyle: EcTheme.small.copyWith(
                              fontSize: 10.5,
                              color: EcColors.mutedSoft,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _KindChip(
                        label: 'All',
                        selected: _kind == null,
                        onTap: () => setState(() => _kind = null),
                      ),
                      for (final kind in FacilityKind.values) ...[
                        const SizedBox(width: 6),
                        _KindChip(
                          label: kind.label,
                          selected: _kind == kind,
                          onTap: () => setState(() => _kind = kind),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (facilities.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(EcRadius.md),
                      border: Border.all(color: EcColors.hairline),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 30,
                          color: EcColors.mutedSoft,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'No facility matches that',
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                        Text(
                          'Try another name, kind or service.',
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < facilities.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == facilities.length - 1 ? 0 : 9,
                      ),
                      child: _DirectoryCard(
                        facility: facilities[i],
                        saved: state.isFacilitySaved(facilities[i].id),
                        onOpen: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CareFacilityScreen(facility: facilities[i]),
                          ),
                        ),
                        onSave: () {
                          state.toggleFacilitySaved(facilities[i].id);
                          ecSnack(
                            context,
                            state.isFacilitySaved(facilities[i].id)
                                ? '${facilities[i].name} saved.'
                                : '${facilities[i].name} removed from saved.',
                          );
                        },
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

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _DirectoryCard extends StatelessWidget {
  const _DirectoryCard({
    required this.facility,
    required this.saved,
    required this.onOpen,
    required this.onSave,
  });

  final CareFacility facility;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: facility.kind.soft,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                facility.kind.icon,
                size: 19,
                color: facility.kind.color,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          facility.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                        ),
                      ),
                      EcPressable(
                        onTap: onSave,
                        child: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 17,
                          color: saved
                              ? EcColors.emerald600
                              : EcColors.mutedSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${facility.typeLine} · ${facility.distanceLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${facility.services.take(3).join(' · ')} · ${facility.hoursLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: facility.kind.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${facility.etaMinutes} min',
                  style: EcTheme.number.copyWith(
                    fontSize: 11,
                    color: facility.kind.color,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: EcColors.mutedSoft,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
