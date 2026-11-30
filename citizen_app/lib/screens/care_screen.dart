import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_icons.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';

enum _CareFilter { all, emergency, open }

class CareScreen extends StatefulWidget {
  const CareScreen({
    super.key,
    required this.saved,
    required this.onOpenFacility,
    required this.onOpenRoute,
    required this.onOpenProgramme,
    required this.onOpenAssistance,
    required this.onToggleSaved,
  });

  final Set<String> saved;
  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Facility> onOpenRoute;
  final ValueChanged<Programme> onOpenProgramme;
  final VoidCallback onOpenAssistance;
  final ValueChanged<String> onToggleSaved;

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  final _search = TextEditingController();
  String _query = '';
  _CareFilter _filter = _CareFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Facility> get _visible {
    final q = _query.trim().toLowerCase();
    var list = CareData.publicFacilities.where((facility) {
      if (q.isEmpty) return true;
      final haystack = [
        facility.name,
        facility.type,
        facility.address,
        ...facility.services.map((service) => service.name),
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList(growable: false);

    if (_filter == _CareFilter.emergency) {
      list = list
          .where((f) => f.open24 || f.er != 'No emergency room')
          .toList(growable: false);
    } else if (_filter == _CareFilter.open) {
      list = list.where((f) => f.open24).toList(growable: false);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final hero = CareData.facilityById('cdh');
    final list = _visible;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 126),
      child: EcReveal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 14),
            _searchField(),
            const SizedBox(height: 10),
            _filters(),
            const SizedBox(height: 12),
            _NearestErCard(
              facility: hero,
              onDetails: () => widget.onOpenFacility(hero),
              onDirections: () => widget.onOpenRoute(hero),
            ),
            const SizedBox(height: 20),
            EcSectionHeader(
              title: _query.isEmpty ? 'Verified facilities' : 'Results for “$_query”',
              trailing: '${list.length} nearby',
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey('${_query}_${_filter.name}'),
                children: [
                  for (final facility in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _FacilityCard(
                        facility: facility,
                        onTap: () => widget.onOpenFacility(facility),
                      ),
                    ),
                  if (list.isEmpty) const _EmptySearch(),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const EcSectionHeader(title: 'Assistance'),
            const SizedBox(height: 8),
            _AssistanceEntry(
              onTap: () => widget.onOpenProgramme(
                CareData.programmeById('malasakit'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(CareData.city.toUpperCase(), style: EcTheme.eyebrow),
              const SizedBox(height: 4),
              Text('Care near you', style: EcTheme.display),
              const SizedBox(height: 4),
              Text(
                'Verified facilities, services and entrances.',
                style: EcTheme.small,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: EcColors.forest,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x140A6B3D),
                blurRadius: 0,
                spreadRadius: 4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'JD',
            style: EcTheme.smallStrong.copyWith(
              color: EcColors.lime,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchField() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.line),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: EcColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: EcTheme.body.copyWith(fontSize: 11),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search name, service, barangay…',
                hintStyle: EcTheme.small.copyWith(color: const Color(0xFF8A9C91)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: EcColors.emeraldSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.tune_rounded, size: 14, color: EcColors.emerald),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CareChip(
            label: 'All',
            icon: Icons.apps_rounded,
            active: _filter == _CareFilter.all,
            onTap: () => setState(() => _filter = _CareFilter.all),
          ),
          const SizedBox(width: 6),
          _CareChip(
            label: 'Emergency',
            icon: Icons.emergency_rounded,
            active: _filter == _CareFilter.emergency,
            onTap: () => setState(() => _filter = _CareFilter.emergency),
          ),
          const SizedBox(width: 6),
          _CareChip(
            label: 'Open 24/7',
            icon: Icons.schedule_rounded,
            active: _filter == _CareFilter.open,
            onTap: () => setState(() => _filter = _CareFilter.open),
          ),
          const SizedBox(width: 6),
          const _CareChip(label: 'Verified', icon: Icons.verified_rounded),
        ],
      ),
    );
  }
}

class _CareChip extends StatelessWidget {
  const _CareChip({
    required this.label,
    required this.icon,
    this.active = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFFEAF6EE) : EcColors.ink2;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: EcCurves.enter,
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? EcColors.forest : const Color(0xB3FFFFFF),
          borderRadius: BorderRadius.circular(EcRadius.pill),
          border: Border.all(color: active ? EcColors.forest : EcColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: active ? EcColors.lime : EcColors.muted),
            const SizedBox(width: 4),
            Text(
              label,
              style: EcTheme.smallStrong.copyWith(fontSize: 8.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearestErCard extends StatelessWidget {
  const _NearestErCard({
    required this.facility,
    required this.onDirections,
    required this.onDetails,
  });

  final Facility facility;
  final VoidCallback onDirections;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(EcRadius.hero),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [EcColors.forest, EcColors.forest3],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x2E08251A),
              blurRadius: 30,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _HeroMapPainter())),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.near_me_rounded, size: 12, color: EcColors.lime),
                      const SizedBox(width: 4),
                      Text(
                        'NEAREST EMERGENCY ROOM',
                        style: EcTheme.eyebrow.copyWith(
                          color: EcColors.lime,
                          fontSize: 7.5,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    facility.name,
                    style: EcTheme.title.copyWith(color: const Color(0xFFEDF8F1)),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      EcPill(label: facility.distance, tone: EcTone.lime, icon: Icons.near_me_rounded),
                      EcPill(label: facility.drive, tone: EcTone.gray, icon: Icons.directions_car_rounded),
                      EcPill(label: facility.er, tone: EcTone.green, icon: Icons.schedule_rounded),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _HeroAction(
                        label: 'Directions',
                        icon: Icons.directions_rounded,
                        primary: true,
                        onTap: onDirections,
                      ),
                      const SizedBox(width: 6),
                      _HeroAction(
                        label: 'Details',
                        icon: Icons.info_outline_rounded,
                        onTap: onDetails,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMapPainter extends CustomPainter {
  const _HeroMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = const Color(0x29C7F26A)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(-20, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.35, size.width + 20, size.height * 0.55);
    canvas.drawPath(path, road);

    final cross = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.32, -10),
      Offset(size.width * 0.56, size.height + 10),
      cross,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.22),
      34,
      Paint()..color = const Color(0x1AC7F26A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: primary ? EcColors.lime : const Color(0x1AFFFFFF),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: primary ? EcColors.lime : const Color(0x1FFFFFFF),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: primary ? EcColors.forest : const Color(0xFFF0FAF3),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 8.5,
                color: primary ? EcColors.forest : const Color(0xFFF0FAF3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  const _FacilityCard({required this.facility, required this.onTap});

  final Facility facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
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
                const SizedBox(height: 2),
                Text(
                  '${facility.type} · ${facility.address}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.small.copyWith(fontSize: 8.5),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    EcPill(label: facility.distance, tone: EcTone.gray, icon: Icons.near_me_rounded),
                    EcPill(
                      label: facility.open24 ? 'Open 24/7' : 'See hours',
                      tone: facility.open24 ? EcTone.green : EcTone.gray,
                      icon: Icons.schedule_rounded,
                    ),
                    EcPill(
                      label: facility.verification == 'Verified' ? 'Verified' : facility.verification,
                      tone: facility.verification == 'Verified' ? EcTone.lime : EcTone.amber,
                      icon: facility.verification == 'Verified' ? Icons.verified_rounded : Icons.pending_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFFA7B7AD)),
        ],
      ),
    );
  }
}

class _AssistanceEntry extends StatelessWidget {
  const _AssistanceEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B2B1D), EcColors.forest3],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E08251A),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0x29C7F26A),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.volunteer_activism_rounded, size: 18, color: EcColors.lime),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Malasakit Center',
                    style: EcTheme.h3.copyWith(color: const Color(0xFFEAF6EE), fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hospital bill assistance · verify eligibility',
                    style: EcTheme.small.copyWith(color: const Color(0xFF9FC1AD), fontSize: 8.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF9FC1AD)),
          ],
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Text(
        'No published facility matches that search.',
        style: EcTheme.small,
      ),
    );
  }
}

