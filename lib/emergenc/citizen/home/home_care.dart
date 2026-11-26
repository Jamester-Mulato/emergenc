import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../care/care_data.dart';
import '../care/care_models.dart';

/// The home sheet, laid out exactly like the reference app:
/// header → hint → best match → intent row → near you → browse by type →
/// see all. Only the visual language is EmergenC.
class HomeCareDeck extends StatelessWidget {
  const HomeCareDeck({
    super.key,
    required this.need,
    required this.ranked,
    required this.filters,
    required this.savedIds,
    required this.onNeed,
    required this.onOpen,
    required this.onSave,
    required this.onCall,
    required this.onRoute,
    required this.onFilter,
    required this.onHotline,
    required this.onSeeAll,
    required this.onKind,
  });

  final CareNeed need;
  final List<RankedCare> ranked;
  final CareFilters filters;
  final Set<String> savedIds;
  final ValueChanged<CareNeed> onNeed;
  final ValueChanged<CareFacility> onOpen;
  final ValueChanged<CareFacility> onSave;
  final ValueChanged<CareFacility> onCall;
  final ValueChanged<CareFacility> onRoute;
  final VoidCallback onFilter;
  final VoidCallback onHotline;
  final VoidCallback onSeeAll;
  final ValueChanged<FacilityKind> onKind;

  static const _needs = <CareNeed>[
    CareNeed.bestMatch,
    CareNeed.emergency,
    CareNeed.consultation,
    CareNeed.pharmacy,
    CareNeed.laboratory,
    CareNeed.maternity,
    CareNeed.mentalHealth,
  ];

  @override
  Widget build(BuildContext context) {
    final best = ranked.isEmpty ? null : ranked.first;
    final nearby = ranked.skip(1).take(3).toList();
    final title = need == CareNeed.bestMatch ? 'Care near you' : need.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    need == CareNeed.bestMatch ? 'FIND CARE' : 'CARE NEED',
                    style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 3),
                  Text(title, style: EcTheme.h2.copyWith(fontSize: 24)),
                  const SizedBox(height: 3),
                  Text(
                    'Ranked by distance, hours and what each facility can do.',
                    style: EcTheme.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            _HeaderAction(
              icon: Icons.tune_rounded,
              badge: filters.activeCount,
              onTap: onFilter,
            ),
            const SizedBox(width: 6),
            _HeaderAction(icon: Icons.support_agent_rounded, onTap: onHotline),
          ],
        ),
        if (need != CareNeed.bestMatch) ...[
          const SizedBox(height: 8),
          Text(
            need.hint,
            style: EcTheme.small.copyWith(fontSize: 11.5, height: 1.45),
          ),
        ],
        const SizedBox(height: 12),
        if (best != null)
          _BestMatchCard(
            ranked: best,
            saved: savedIds.contains(best.facility.id),
            onOpen: () => onOpen(best.facility),
            onSave: () => onSave(best.facility),
            onCall: () => onCall(best.facility),
            onRoute: () => onRoute(best.facility),
          )
        else
          _EmptyResults(onReset: onFilter),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final item in _needs) ...[
                _NeedChip(
                  need: item,
                  selected: need == item,
                  onTap: () => onNeed(item),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        if (nearby.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Near you', style: EcTheme.h3.copyWith(fontSize: 18)),
                    Text(
                      'Closest high-signal options',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPressable(
                onTap: onSeeAll,
                child: Text(
                  'See all ${ranked.length}',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          for (var i = 0; i < nearby.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == nearby.length - 1 ? 0 : 9),
              child: _NearbyCard(
                ranked: nearby[i],
                saved: savedIds.contains(nearby[i].facility.id),
                onOpen: () => onOpen(nearby[i].facility),
                onSave: () => onSave(nearby[i].facility),
              ),
            ),
        ],
        const SizedBox(height: 18),
        Text('Browse by type', style: EcTheme.h3.copyWith(fontSize: 18)),
        const SizedBox(height: 9),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: 2.3,
          children: [
            _KindTile(
              kind: FacilityKind.hospital,
              count: CareData.countOf(FacilityKind.hospital),
              onTap: () => onKind(FacilityKind.hospital),
            ),
            _KindTile(
              kind: FacilityKind.clinic,
              count: CareData.countOf(FacilityKind.clinic),
              onTap: () => onKind(FacilityKind.clinic),
            ),
            _KindTile(
              kind: FacilityKind.pharmacy,
              count: CareData.countOf(FacilityKind.pharmacy),
              onTap: () => onKind(FacilityKind.pharmacy),
            ),
            _KindTile(
              kind: FacilityKind.laboratory,
              count: CareData.countOf(FacilityKind.laboratory),
              onTap: () => onKind(FacilityKind.laboratory),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onSeeAll,
            style: OutlinedButton.styleFrom(
              foregroundColor: EcColors.emerald700,
              side: const BorderSide(color: EcColors.emerald300),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'See all ${ranked.length} facilities',
              style: EcTheme.button.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: EcColors.emerald700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'EmergenC supports 911 and never replaces it. Sample listings only.',
          style: EcTheme.tiny.copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: EcColors.border),
              boxShadow: EcShadows.soft,
            ),
            child: Icon(icon, size: 16, color: EcColors.ink2),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: EcColors.emerald700,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BestMatchCard extends StatelessWidget {
  const _BestMatchCard({
    required this.ranked,
    required this.saved,
    required this.onOpen,
    required this.onSave,
    required this.onCall,
    required this.onRoute,
  });

  final RankedCare ranked;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onSave;
  final VoidCallback onCall;
  final VoidCallback onRoute;

  @override
  Widget build(BuildContext context) {
    final facility = ranked.facility;
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF042416), Color(0xFF0A4B30)],
          ),
          borderRadius: BorderRadius.circular(EcRadius.lg),
          boxShadow: EcShadows.greenGlow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.lime,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'BEST MATCH',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: EcColors.emerald900,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    facility.ownership.label.toUpperCase(),
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const Spacer(),
                EcPressable(
                  onTap: onSave,
                  child: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 21,
                    color: saved ? EcColors.lime : Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    facility.kind.icon,
                    size: 23,
                    color: EcColors.lime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facility.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.h3.copyWith(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${facility.kind.label} · ${facility.schedule}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          height: 1.4,
                          color: EcColors.heroMuted,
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
                      facility.distanceLabel,
                      style: EcTheme.number.copyWith(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${facility.etaMinutes} min',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.lime,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                _DarkTag(
                  icon: facility.isOpenNow
                      ? Icons.check_circle_rounded
                      : Icons.schedule_rounded,
                  label: facility.isOpenNow ? 'OPEN NOW' : 'CLOSED',
                  color: facility.isOpenNow ? EcColors.lime : EcColors.amber,
                ),
                for (final reason in ranked.reasons.take(3))
                  _DarkTag(label: reason),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _HeroAction(
                    label: 'Call',
                    icon: Icons.call_rounded,
                    onTap: onCall,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _HeroAction(
                    label: 'Route',
                    icon: Icons.alt_route_rounded,
                    onTap: onRoute,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _HeroAction(
                    label: 'Details',
                    icon: Icons.open_in_new_rounded,
                    primary: true,
                    onTap: onOpen,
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

class _DarkTag extends StatelessWidget {
  const _DarkTag({this.icon, required this.label, this.color = Colors.white});

  final IconData? icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 9, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? EcColors.lime : Colors.white.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: primary
                ? EcColors.lime
                : Colors.white.withValues(alpha: .16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: primary ? EcColors.emerald900 : Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: primary ? EcColors.emerald900 : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NeedChip extends StatelessWidget {
  const _NeedChip({
    required this.need,
    required this.selected,
    required this.onTap,
  });

  final CareNeed need;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              need.icon,
              size: 13,
              color: selected ? Colors.white : EcColors.emerald700,
            ),
            const SizedBox(width: 4),
            Text(
              need == CareNeed.bestMatch ? 'Best match' : need.label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({
    required this.ranked,
    required this.saved,
    required this.onOpen,
    required this.onSave,
  });

  final RankedCare ranked;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final facility = ranked.facility;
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
                size: 18,
                color: facility.kind.color,
              ),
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
                    style: EcTheme.smallStrong.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${facility.kind.label} · ${facility.distanceLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      _SmallTag(
                        label: facility.ownership.label.toUpperCase(),
                        color: facility.ownership == Ownership.public
                            ? EcColors.blue800
                            : EcColors.violet,
                        soft: facility.ownership == Ownership.public
                            ? EcColors.blueSoft
                            : EcColors.violetSoft,
                      ),
                      const SizedBox(width: 4),
                      _SmallTag(
                        label: facility.isOpenNow ? 'OPEN' : 'CLOSED',
                        color: facility.isOpenNow
                            ? EcColors.emerald700
                            : EcColors.amber800,
                        soft: facility.isOpenNow
                            ? EcColors.mint
                            : EcColors.amberSoft,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          facility.schedule,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ),
                    ],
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
                    fontSize: 13,
                    color: facility.kind.color,
                  ),
                ),
                EcPressable(
                  onTap: onSave,
                  child: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 17,
                    color: saved ? EcColors.emerald600 : EcColors.mutedSoft,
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

class _SmallTag extends StatelessWidget {
  const _SmallTag({
    required this.label,
    required this.color,
    required this.soft,
  });

  final String label;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: EcTheme.tiny.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.kind,
    required this.count,
    required this.onTap,
  });

  final FacilityKind kind;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: kind.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(kind.icon, size: 16, color: kind.color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kind.plural,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11),
                  ),
                  Text(
                    '$count nearby',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: EcColors.mutedSoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'No facility matches that yet',
            style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
          ),
          const SizedBox(height: 2),
          Text(
            'Try another care need or clear the filters.',
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onReset, child: const Text('Open filters')),
        ],
      ),
    );
  }
}
