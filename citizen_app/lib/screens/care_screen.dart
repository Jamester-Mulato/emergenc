import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../map_art.dart';
import '../theme.dart';
import '../widgets.dart';

class CareScreen extends StatefulWidget {
  const CareScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenFacility,
    required this.onOpenDirections,
    required this.onOpenAssistance,
    required this.onOpenProgramme,
    required this.onOpenSos,
  });

  final ValueChanged<int> onNavigateTab;
  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Facility> onOpenDirections;
  final VoidCallback onOpenAssistance;
  final ValueChanged<Programme> onOpenProgramme;
  final VoidCallback onOpenSos;

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Facility> get _list {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return EcData.facilities;
    return EcData.facilities.where((f) {
      return '${f.name} ${f.type} ${f.area} ${f.tags.map((t) => t.label).join(' ')}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return EcShell(
      title: 'Care Feed',
      subtitle: 'City of Pasig — Verified Care Portal',
      navIndex: 0,
      onNav: widget.onNavigateTab,
      onSos: widget.onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _syncBanner(),
          const SizedBox(height: 14),
          EcSearch(
            controller: _search,
            hint: 'Search facility, service (Trauma, Dialysis), or barangay...',
            onChanged: (value) => setState(() => _query = value),
            onFilter: () {},
          ),
          const SizedBox(height: 10),
          _filters(),
          const SizedBox(height: 14),
          _heroCard(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        'Verified Facilities Near You',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcType.headlineSm.copyWith(fontSize: 16.5),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '14 total',
                      style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      'By Proximity',
                      style: EcType.labelSm.copyWith(
                        color: EcColors.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Symbols.expand_more, size: 15, color: EcColors.secondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (list.isEmpty)
            EcCard(
              child: Text(
                'No published facility matches that search.',
                style: EcType.bodyMd.copyWith(color: EcColors.muted),
              ),
            )
          else
            for (final facility in list) ...[
              _facilityCard(facility),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 2),
          _assistanceCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _syncBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          const EcDot(pulse: true, size: 9),
          const SizedBox(width: 8),
          Text(
            '14 Units Synced',
            style: EcType.headlineSm.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          const EcPill(label: 'Live', tone: EcTone.lime, icon: Symbols.bolt),
        ],
      ),
    );
  }

  Widget _filters() {
    const items = [
      ('All', '14'),
      ('Emergency 24/7', '5'),
      ('Public / LGU', '6'),
      ('Dialysis', '4'),
      ('Maternity', '8'),
    ];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = _filter == item.$1;
          return GestureDetector(
            onTap: () => setState(() => _filter = item.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(
                color: active ? EcColors.primaryContainer : EcColors.surfaceLowest,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0A6B3D),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (item.$1 == 'Emergency 24/7') ...[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(color: EcColors.error, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    item.$1,
                    style: EcType.labelMd.copyWith(
                      color: active ? Colors.white : EcColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: active
                          ? EcColors.primary.withValues(alpha: 0.4)
                          : EcColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.$2,
                      style: EcType.labelSm.copyWith(
                        fontSize: 9,
                        color: active ? Colors.white : EcColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _heroCard() {
    final f = EcData.careHero;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140A6B3D),
            blurRadius: 25,
            offset: Offset(0, 10),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 144,
              child: Stack(
                children: [
                  const Positioned.fill(child: EcMapArt(variant: EcMapVariant.hero)),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: _glassPill(
                      Row(
                        children: [
                          const EcDot(size: 5),
                          const SizedBox(width: 5),
                          Text('C-5 Fast', style: EcType.labelSm.copyWith(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: _glassPill(
                      Row(
                        children: [
                          const Icon(Symbols.near_me, size: 16, color: EcColors.secondary, fill: 1),
                          const SizedBox(width: 4),
                          Text('1.2 km', style: EcType.headlineSm.copyWith(fontSize: 12, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 4),
                          Text('•', style: EcType.labelMd.copyWith(color: EcColors.outlineVariant)),
                          const SizedBox(width: 4),
                          Text('4m', style: EcType.labelMd.copyWith(color: EcColors.secondary, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 42,
                    bottom: 18,
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: EcColors.primary.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: EcColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('You', style: EcType.labelSm.copyWith(fontSize: 9)),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 76,
                    top: 26,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: EcColors.primary,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: EcShadow.card,
                          ),
                          child: Row(
                            children: [
                              const Icon(Symbols.local_hospital, size: 13, color: EcColors.secondaryContainer, fill: 1),
                              const SizedBox(width: 3),
                              Text(
                                'PCGH ER',
                                style: EcType.labelMd.copyWith(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.rotate(
                          angle: 0.785,
                          child: Container(width: 8, height: 8, color: EcColors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.name, style: EcType.headlineMd.copyWith(fontSize: 21)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: EcColors.secondaryContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'OPEN 24/7',
                            style: EcType.labelSm.copyWith(
                              fontSize: 9,
                              color: EcColors.onSecondaryContainer,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(f.area, style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.outline)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    f.drive,
                    style: EcType.headlineMd.copyWith(
                      fontSize: 20,
                      color: EcColors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(f.distance, style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.outline)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _serviceMini(Symbols.bed, 'Trauma', 2, EcColors.secondary)),
              const SizedBox(width: 8),
              Expanded(child: _serviceMini(Symbols.radiology, 'CT / X-Ray', 3, EcColors.primary)),
              const SizedBox(width: 8),
              Expanded(child: _serviceMini(Symbols.prescriptions, 'Rx Stock', 3, EcColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EcPrimaryButton(
                  label: 'Directions',
                  icon: Symbols.directions,
                  height: 48,
                  onTap: () => widget.onOpenDirections(f),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EcPrimaryButton(
                  label: 'Call ER',
                  icon: Symbols.call,
                  height: 48,
                  background: EcColors.surfaceHigh,
                  foreground: EcColors.onSurface,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceMini(IconData icon, String label, int filled, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color, fill: 1),
          const SizedBox(height: 6),
          EcBars(filled: filled, color: color),
          const SizedBox(height: 5),
          Text(
            label.toUpperCase(),
            style: EcType.labelSm.copyWith(
              fontSize: 9,
              color: color == EcColors.secondary ? EcColors.secondary : EcColors.onSurface,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassPill(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: EcShadow.card,
      ),
      child: child,
    );
  }

  Widget _facilityCard(Facility f) {
    return EcCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      onTap: () => widget.onOpenFacility(f),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EcDot(color: f.tone == EcTone.red ? EcColors.error : EcColors.secondary),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcType.headlineSm.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    EcPill(
                      label: f.status,
                      tone: f.statusTone,
                      uppercase: true,
                      icon: f.statusTone == EcTone.red ? Symbols.emergency : null,
                    ),
                    for (final tag in f.tags)
                      EcPill(label: tag.label, tone: tag.tone, icon: tag.icon),
                  ],
                ),
                const SizedBox(height: 6),
                EcBars(
                  filled: f.tone == EcTone.red ? 3 : 2,
                  color: f.tone == EcTone.red ? EcColors.error : EcColors.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                f.drive,
                style: EcType.headlineSm.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              Text(f.distance, style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.outline)),
              const SizedBox(height: 7),
              Row(
                children: [
                  _smallAction(
                    icon: f.phone.isEmpty ? Symbols.directions_walk : Symbols.call,
                    filled: false,
                    onTap: () {},
                  ),
                  const SizedBox(width: 5),
                  _smallAction(
                    icon: Symbols.directions,
                    filled: true,
                    onTap: () => widget.onOpenDirections(f),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallAction({required IconData icon, required bool filled, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: filled ? EcColors.primary : EcColors.surfaceHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 18,
          color: filled ? Colors.white : EcColors.onSurface,
          fill: 1,
        ),
      ),
    );
  }

  Widget _assistanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(24),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: EcColors.surfaceLowest,
              borderRadius: BorderRadius.circular(16),
              boxShadow: EcShadow.card,
            ),
            child: const Icon(Symbols.account_balance_wallet, size: 22, color: EcColors.primary, fill: 1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PASIG HOSPITAL AID',
                  style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.outline, letterSpacing: 0.7),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₱50,000',
                      style: EcType.headlineMd.copyWith(
                        fontSize: 20,
                        color: EcColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const EcDot(size: 6),
                    const SizedBox(width: 4),
                    Text(
                      'Active',
                      style: EcType.labelSm.copyWith(
                        fontSize: 10,
                        color: EcColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          EcPrimaryButton(
            label: 'Grant',
            icon: Symbols.checklist,
            height: 36,
            expand: false,
            onTap: () => widget.onOpenProgramme(EcData.featuredProgramme),
          ),
        ],
      ),
    );
  }
}
