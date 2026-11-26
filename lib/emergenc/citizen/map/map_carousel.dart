import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../care/care_models.dart';
import 'map_models.dart';

/// Horizontal, snapping carousel of the filtered care network. The nearest
/// verified card carries the badge; the selected card drives the map preview.
class CareMapCarousel extends StatelessWidget {
  const CareMapCarousel({
    super.key,
    required this.items,
    required this.selectedId,
    required this.savedIds,
    required this.pageController,
    required this.onPageChanged,
    required this.onSelect,
    required this.onOpen,
    required this.onCall,
    required this.onSave,
    required this.onDirections,
    required this.onHide,
  });

  final List<CareMapItem> items;
  final String? selectedId;
  final Set<String> savedIds;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<CareMapItem> onSelect;
  final ValueChanged<CareMapItem> onOpen;
  final ValueChanged<CareMapItem> onCall;
  final ValueChanged<CareMapItem> onSave;
  final ValueChanged<CareMapItem> onDirections;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .96),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: EcColors.border),
            boxShadow: EcShadows.soft,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_rounded,
                size: 12,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 4),
              Text(
                'Verified care',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: EcColors.ink,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: EcColors.mint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${items.length}',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald800,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              EcPressable(
                onTap: onHide,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Hide',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: EcColors.emerald700,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 15,
                      color: EcColors.emerald700,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 204,
          child: PageView.builder(
            controller: pageController,
            itemCount: items.length,
            onPageChanged: onPageChanged,
            padEnds: true,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: CareMapCard(
                  item: item,
                  selected: item.facility.id == selectedId,
                  saved: savedIds.contains(item.facility.id),
                  onTap: () => onSelect(item),
                  onOpen: () => onOpen(item),
                  onCall: () => onCall(item),
                  onSave: () => onSave(item),
                  onDirections: () => onDirections(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CareMapCard extends StatelessWidget {
  const CareMapCard({
    super.key,
    required this.item,
    required this.selected,
    required this.saved,
    required this.onTap,
    required this.onOpen,
    required this.onCall,
    required this.onSave,
    required this.onDirections,
  });

  final CareMapItem item;
  final bool selected;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  final VoidCallback onCall;
  final VoidCallback onSave;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final facility = item.facility;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF2FCF6)],
                )
              : EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.lg),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.hairline,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected ? EcShadows.floating : EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (item.nearest) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.lime,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.near_me_rounded,
                          size: 9,
                          color: EcColors.emerald900,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'NEAREST',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .4,
                            color: EcColors.emerald900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: facility.kind.soft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        facility.kind.icon,
                        size: 9,
                        color: facility.kind.color,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        facility.kind.label.toUpperCase(),
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                          color: facility.kind.color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (facility.verified) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.verified_rounded,
                    size: 11,
                    color: EcColors.emerald500,
                  ),
                ],
                const Spacer(),
                EcPressable(
                  onTap: onSave,
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: saved ? EcColors.mintDeep : EcColors.surface2,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 14,
                      color: saved ? EcColors.emerald700 : EcColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              facility.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.h3.copyWith(fontSize: 15.5, height: 1.18),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _RouteFact(value: item.distanceLabel, label: 'route'),
                const SizedBox(width: 12),
                _RouteFact(value: item.driveLabel, label: 'drive'),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: facility.mapOpenSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: facility.mapOpenColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        facility.mapOpenLabel,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: facility.mapOpenColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(
                  Icons.medical_services_outlined,
                  size: 10,
                  color: facility.kind.color,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.servicesLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: EcColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                _CardIconButton(
                  icon: Icons.call_rounded,
                  tooltip: 'Call',
                  color: EcColors.emerald700,
                  soft: EcColors.mint,
                  onTap: onCall,
                ),
                const SizedBox(width: 5),
                _CardIconButton(
                  icon: Icons.alt_route_rounded,
                  tooltip: 'Directions',
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                  onTap: onDirections,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: EcPressable(
                    onTap: onOpen,
                    child: Container(
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: EcGradients.hero,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: EcShadows.greenGlow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Open',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: EcColors.lime,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteFact extends StatelessWidget {
  const _RouteFact({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(
            fontSize: 13,
            color: value == '—' ? EcColors.mutedSoft : EcColors.ink,
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class _CardIconButton extends StatelessWidget {
  const _CardIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: EcPressable(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: .14)),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}
