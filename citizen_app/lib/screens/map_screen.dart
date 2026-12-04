import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../map_art.dart';
import '../theme.dart';
import '../widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenFacility,
    required this.onOpenDirections,
    required this.onOpenSos,
  });

  final ValueChanged<int> onNavigateTab;
  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Facility> onOpenDirections;
  final VoidCallback onOpenSos;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _selected = 'pcgh';
  String _filter = 'All';

  static const _pins = [
    ('rizal', 0.62, 0.28, 'Rizal Med (ER)', Symbols.emergency),
    ('pcch', 0.35, 0.4, "Pasig Children's", Symbols.child_care),
    ('san-nicolas', 0.48, 0.55, 'San Nicolas Clinic', Symbols.vaccines),
    ('pinagbuhatan', 0.7, 0.66, 'Pinagbuhatan Super HC', Symbols.biotech),
    ('pcgh', 0.42, 0.8, 'Pasig City General Hospital', Symbols.local_hospital),
  ];

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'Health Map',
      subtitle: 'City of Pasig — Verified Care Portal',
      navIndex: 1,
      onNav: widget.onNavigateTab,
      onSos: widget.onOpenSos,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              const Positioned.fill(child: EcMapArt(variant: EcMapVariant.full)),
              Positioned(
                left: 16,
                right: 16,
                top: 12,
                child: Row(
                  children: [
                    Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: EcShadow.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.local_hospital, size: 18, color: EcColors.primary, fill: 1),
                          const SizedBox(width: 7),
                          Text(
                            '14 Nearby',
                            style: EcType.labelMd.copyWith(
                              color: EcColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _mapButton(Symbols.tune),
                    const SizedBox(width: 7),
                    _mapButton(Symbols.my_location),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 62,
                child: SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final item in ['All', '24/7 ER', 'Maternity', 'Pharmacy'])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => setState(() => _filter = item),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: _filter == item
                                    ? EcColors.primaryContainer
                                    : EcColors.surfaceLowest.withValues(alpha: 0.94),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: EcShadow.card,
                              ),
                              child: Row(
                                children: [
                                  if (item == 'All') ...[
                                    Icon(
                                      Symbols.apps,
                                      size: 14,
                                      color: _filter == item ? Colors.white : EcColors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  if (item == '24/7 ER') ...[
                                    const Icon(Symbols.emergency, size: 14, color: EcColors.error, fill: 1),
                                    const SizedBox(width: 4),
                                  ],
                                  if (item == 'Maternity') ...[
                                    const Icon(Symbols.pregnant_woman, size: 14, color: EcColors.secondary, fill: 1),
                                    const SizedBox(width: 4),
                                  ],
                                  if (item == 'Pharmacy') ...[
                                    const Icon(Symbols.medication, size: 14, color: EcColors.secondary, fill: 1),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    item,
                                    style: EcType.labelMd.copyWith(
                                      fontSize: 11,
                                      color: _filter == item ? Colors.white : EcColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              for (final pin in _pins)
                Positioned(
                  left: constraints.maxWidth * pin.$2 - 14,
                  top: constraints.maxHeight * pin.$3 - 14,
                  child: _Pin(
                    label: pin.$4,
                    icon: pin.$5,
                    selected: _selected == pin.$1,
                    onTap: () => setState(() => _selected = pin.$1),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: 230,
                child: Column(
                  children: [
                    _mapButton(Symbols.layers),
                    const SizedBox(height: 8),
                    _mapButton(Symbols.add),
                    const SizedBox(height: 8),
                    _mapButton(Symbols.remove),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _selectedCard(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mapButton(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        boxShadow: EcShadow.card,
      ),
      child: Icon(icon, size: 20, color: EcColors.onSurface),
    );
  }

  Widget _selectedCard() {
    final f = EcData.careHero;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: EcShadow.modal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Pasig City General', style: EcType.headlineSm.copyWith(fontSize: 16)),
              const SizedBox(width: 6),
              EcPill(label: 'L3', tone: EcTone.gray),
              const Spacer(),
              EcPill(label: 'Open', tone: EcTone.green, dot: true),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Symbols.near_me, size: 14, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 4),
              Text('1.2 km • 4m', style: EcType.labelMd.copyWith(fontSize: 11)),
              const Spacer(),
              Text(
                'Trauma ER',
                style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.error, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _stat(Symbols.emergency, '24/7 ER', 'Ambulance')),
              const SizedBox(width: 6),
              Expanded(child: _stat(Symbols.bed, 'ER Beds', '14')),
              const SizedBox(width: 6),
              Expanded(child: _stat(Symbols.schedule, 'Triage', '<8m')),
              const SizedBox(width: 6),
              Expanded(child: _stat(Symbols.bloodtype, 'Blood', 'Ready')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EcPrimaryButton(
                  label: 'Route',
                  icon: Symbols.navigation,
                  height: 44,
                  onTap: () => widget.onOpenDirections(f),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EcPrimaryButton(
                  label: 'Call',
                  icon: Symbols.call,
                  height: 44,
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

  Widget _stat(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: BoxDecoration(
        color: EcColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 17, color: EcColors.secondary, fill: 1),
          const SizedBox(height: 3),
          Text(title, style: EcType.labelSm.copyWith(fontSize: 8)),
          Text(
            value,
            style: EcType.labelSm.copyWith(
              fontSize: 9,
              color: EcColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedScale(
            scale: selected ? 1.15 : 1,
            duration: const Duration(milliseconds: 180),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? EcColors.primaryContainer : EcColors.surfaceLowest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: EcShadow.card,
              ),
              transform: Matrix4.rotationZ(0.785),
              child: Transform.rotate(
                angle: -0.785,
                child: Icon(
                  icon,
                  size: 13,
                  color: selected ? Colors.white : EcColors.secondary,
                  fill: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: EcColors.surfaceLowest.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
