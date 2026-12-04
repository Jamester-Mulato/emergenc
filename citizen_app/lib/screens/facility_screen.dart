import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class FacilityScreen extends StatelessWidget {
  const FacilityScreen({
    super.key,
    required this.facility,
    required this.onBack,
    required this.onOpenDirections,
    required this.onOpenSos,
  });

  final Facility facility;
  final VoidCallback onBack;
  final VoidCallback onOpenDirections;
  final VoidCallback onOpenSos;

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'Facility Details',
      subtitle: 'Pasig Health Network',
      onBack: onBack,
      onSos: onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Row(
            children: [
              const EcPill(label: 'Verified Record', tone: EcTone.green, icon: Symbols.verified),
              const Spacer(),
              const Icon(Symbols.sync, size: 14, color: EcColors.secondary),
              const SizedBox(width: 4),
              Text('Health Office Sync • Today, 08:30 AM', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Level 3 Tertiary Center',
            style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.secondary, letterSpacing: 0.7),
          ),
          const SizedBox(height: 4),
          Text('Pasig City General Hospital', style: EcType.headlineXl.copyWith(fontSize: 31)),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Symbols.location_on, size: 16, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'M. Eusebio Avenue, Barangay Maybunga, Pasig City',
                  style: EcType.labelMd.copyWith(fontSize: 11, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Symbols.near_me, size: 14, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 4),
              Text('1.2 km away • Approx. 4 min drive', style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const EcPill(label: 'Fast Flow', tone: EcTone.green, dot: true),
              const SizedBox(width: 6),
              const EcPill(label: 'West Gate Entry', tone: EcTone.gray, icon: Symbols.near_me),
              const Spacer(),
              EcPrimaryButton(
                label: 'Call ER Desk',
                icon: Symbols.call,
                height: 38,
                expand: false,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 14),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Symbols.sensors, size: 17, color: EcColors.secondary, fill: 1),
                    const SizedBox(width: 6),
                    Text('Live Capacity', style: EcType.headlineSm.copyWith(fontSize: 14)),
                    const Spacer(),
                    const EcPill(label: 'Active • 22m ago', tone: EcTone.green, dot: true),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _capacity(Symbols.emergency, '82%', 'Trauma Bay', 'Fast Flow', EcColors.error)),
                    const SizedBox(width: 8),
                    Expanded(child: _capacity(Symbols.monitor_heart, '2 Free', 'ICU Critical', 'Operational', EcColors.secondary)),
                    const SizedBox(width: 8),
                    Expanded(child: _capacity(Symbols.radiology, '0m', 'Diagnostics', 'CT Ready', EcColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Symbols.alt_route, size: 17, color: EcColors.primary, fill: 1),
                    const SizedBox(width: 6),
                    Text('Emergency Access Point', style: EcType.headlineSm.copyWith(fontSize: 14)),
                    const Spacer(),
                    const EcPill(label: 'West Gate', tone: EcTone.lime),
                  ],
                ),
                const SizedBox(height: 3),
                Text('Trauma & ER West Entrance', style: EcType.headlineSm.copyWith(fontSize: 16)),
                const SizedBox(height: 8),
                _accessRow(Symbols.emergency, 'Night Access', 'West Gate • Eusebio cor. C. Raymundo'),
                _accessRow(Symbols.my_location, '14.5782° N, 121.0874° E', 'Post 6 PM • Lobby Locked'),
                _accessRow(Symbols.login, 'West Gate', 'All Arrivals'),
                _accessRow(Symbols.local_fire_department, 'Landmark', 'Fire Substation 1'),
                _accessRow(Symbols.directions_car, 'Bay 2 In', '2'),
                _accessRow(Symbols.warning, 'Flash Hazards', '3'),
                _accessRow(Symbols.badge, 'Nurse Window', 'Verified'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('Verified Emergency Services', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              const EcPill(label: '24/7 Active', tone: EcTone.green, dot: true),
            ],
          ),
          const SizedBox(height: 9),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.7,
            children: const [
              _ServiceTile(Symbols.medical_services, 'Trauma'),
              _ServiceTile(Symbols.child_care, 'Pedia ICU'),
              _ServiceTile(Symbols.water_drop, 'Dialysis'),
              _ServiceTile(Symbols.radiology, 'CT / X-Ray'),
              _ServiceTile(Symbols.biotech, 'Blood Bank'),
              _ServiceTile(Symbols.pregnant_woman, 'OB-GYN'),
            ],
          ),
          const SizedBox(height: 14),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Symbols.contact_phone, size: 17, color: EcColors.primary, fill: 1),
                    const SizedBox(width: 6),
                    Text('Official Direct Extensions', style: EcType.headlineSm.copyWith(fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 4),
                _extension('Emergency Triage Hotline', '(02) 8643-0000 loc. 101 • 24 Hours'),
                _extension('Ambulance Dispatch Liaison', '(02) 8643-0000 loc. 112'),
                _extension('Social Service & AICS Desk', '(02) 8643-0000 loc. 205 • 8 AM - 5 PM'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          EcPrimaryButton(
            label: 'Directions to ER West Gate',
            icon: Symbols.directions,
            onTap: onOpenDirections,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _capacity(IconData icon, String value, String title, String detail, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: color, fill: 1),
          const SizedBox(height: 4),
          Text(value, style: EcType.headlineSm.copyWith(fontSize: 16, color: color, fontWeight: FontWeight.w800)),
          Text(title, style: EcType.labelSm.copyWith(fontSize: 9)),
          Text(detail, style: EcType.labelSm.copyWith(fontSize: 8, color: color)),
        ],
      ),
    );
  }

  Widget _accessRow(IconData icon, String title, String detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 15, color: EcColors.secondary, fill: 1),
          const SizedBox(width: 7),
          Expanded(child: Text(title, style: EcType.labelMd.copyWith(fontSize: 11))),
          Flexible(
            child: Text(
              detail,
              textAlign: TextAlign.right,
              style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _extension(String title, String detail) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface)),
                Text(detail, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              ],
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: EcColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Symbols.call, size: 17, color: EcColors.primary, fill: 1),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: EcColors.secondary, fill: 1),
          const SizedBox(width: 7),
          Text(label, style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface)),
        ],
      ),
    );
  }
}
