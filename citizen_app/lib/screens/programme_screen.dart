import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class ProgrammeScreen extends StatefulWidget {
  const ProgrammeScreen({
    super.key,
    required this.programme,
    required this.onBack,
    required this.onOpenSos,
  });

  final Programme programme;
  final VoidCallback onBack;
  final VoidCallback onOpenSos;

  @override
  State<ProgrammeScreen> createState() => _ProgrammeScreenState();
}

class _ProgrammeScreenState extends State<ProgrammeScreen> {
  final Set<int> _checked = {};

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'Programme Detail',
      subtitle: 'Pasig Civic Health Network',
      onBack: widget.onBack,
      onSos: widget.onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Row(
            children: [
              const EcPill(label: 'CSWDO • Pasig City', tone: EcTone.gray, icon: Symbols.verified),
              const Spacer(),
              const EcPill(label: 'Active Guarantee', tone: EcTone.green, dot: true),
            ],
          ),
          const SizedBox(height: 8),
          Text('Medical Financial Assistance', style: EcType.headlineMd.copyWith(fontSize: 24)),
          const SizedBox(height: 2),
          Text(
            'AICS Health Subsidy & Hospitalization Grant',
            style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.secondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _benefitHero(),
          const SizedBox(height: 12),
          _whoCanApply(),
          const SizedBox(height: 12),
          _documents(),
          const SizedBox(height: 12),
          _coveredBenefits(),
          const SizedBox(height: 12),
          _intakeDesk(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _benefitHero() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: EcColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x380A6B3D), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -34,
            child: Icon(Symbols.volunteer_activism, size: 170, color: Colors.white.withValues(alpha: 0.06)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Row(
                    children: const [
                      Icon(Symbols.shield, size: 15, color: EcColors.onPrimaryContainer, fill: 1),
                      SizedBox(width: 4),
                      Text(
                        'GUARANTEE LETTER (GL)',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: EcColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const EcPill(label: '100% Subsidized', tone: EcTone.lime),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '₱50,000',
                    style: EcType.headlineXl.copyWith(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'MAX / PATIENT',
                    style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onPrimaryContainer, letterSpacing: 0.6),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Symbols.speed, size: 14, color: EcColors.onPrimaryContainer, fill: 1),
                        const SizedBox(width: 4),
                        Text('Full Subsidy Cap', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onPrimaryContainer)),
                        const Spacer(),
                        Text('₱0 → ₱50k', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onPrimaryContainer)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        height: 8,
                        color: Colors.white.withValues(alpha: 0.2),
                        child: const FractionallySizedBox(
                          widthFactor: 1,
                          alignment: Alignment.centerLeft,
                          child: ColoredBox(color: EcColors.secondaryContainer),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: const [
                  Expanded(child: _HeroChip(Symbols.hotel, 'Inpatient & Rx')),
                  SizedBox(width: 6),
                  Expanded(child: _HeroChip(Symbols.all_inclusive, 'Rolling Open')),
                  SizedBox(width: 6),
                  Expanded(child: _HeroChip(Symbols.desk, 'On-Desk Only')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whoCanApply() {
    return _section(
      icon: Symbols.how_to_reg,
      title: 'Who Can Apply',
      child: Row(
        children: const [
          Expanded(child: _Pictogram(Symbols.badge, 'Pasig Voter or Indigent')),
          SizedBox(width: 7),
          Expanded(child: _Pictogram(Symbols.local_hospital, 'Admitted Patient')),
          SizedBox(width: 7),
          Expanded(child: _Pictogram(Symbols.diversity_1, 'Relative Filer Allowed')),
        ],
      ),
    );
  }

  Widget _documents() {
    final count = _checked.length;
    return _section(
      icon: Symbols.fact_check,
      title: 'Required Documents',
      trailing: EcPill(label: '$count of 4 Ready', tone: EcTone.green),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 6,
              color: EcColors.surfaceContainer,
              child: FractionallySizedBox(
                widthFactor: count / 4,
                alignment: Alignment.centerLeft,
                child: const ColoredBox(color: EcColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 7,
            crossAxisSpacing: 7,
            childAspectRatio: 1.5,
            children: [
              for (var i = 0; i < EcData.documents.length; i++)
                _DocumentCard(
                  document: EcData.documents[i],
                  checked: _checked.contains(i),
                  onTap: () => setState(() {
                    if (!_checked.add(i)) _checked.remove(i);
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _coveredBenefits() {
    return _section(
      icon: Symbols.health_and_safety,
      title: 'Covered Benefits',
      trailing: const EcPill(label: '4 Pillars', tone: EcTone.gray),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 7,
        crossAxisSpacing: 7,
        childAspectRatio: 1.65,
        children: const [
          _Benefit(Symbols.cardiology, 'Inpatient & Surgery', 'ICU, OR, Recovery'),
          _Benefit(Symbols.radiology, 'Diagnostics', 'CT, MRI, 2D Echo'),
          _Benefit(Symbols.bloodtype, 'Hemodialysis', 'Kits & EPO Injections'),
          _Benefit(Symbols.medication, 'Prescription Meds', 'Chemo & Maintenance'),
        ],
      ),
    );
  }

  Widget _intakeDesk() {
    return EcCard(
      radius: 20,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Symbols.pin_drop, size: 18, color: EcColors.primary, fill: 1),
              const SizedBox(width: 6),
              Expanded(
                child: Text('CSWDO Intake • Caruncho Ave', style: EcType.headlineSm.copyWith(fontSize: 15)),
              ),
              const EcPill(label: 'Open', tone: EcTone.green, dot: true),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Symbols.schedule, size: 15, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 5),
              Text(
                'Mon – Fri • 8:00 AM – 5:00 PM',
                style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurfaceVariant),
              ),
            ],
          ),
          Text(
            'Intake cutoff: 3:30 PM',
            style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: EcPrimaryButton(
                  label: 'Call CSWDO Intake (Loc. 520)',
                  icon: Symbols.call,
                  height: 44,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 8),
              EcPrimaryButton(
                label: 'Official Portal',
                icon: Symbols.open_in_new,
                height: 44,
                expand: false,
                background: EcColors.surfaceHigh,
                foreground: EcColors.onSurface,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return EcCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: EcColors.primary, fill: 1),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: EcType.headlineSm.copyWith(fontSize: 15))),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: EcColors.onPrimaryContainer, fill: 1),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Pictogram extends StatelessWidget {
  const _Pictogram(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: EcColors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: EcColors.onSecondaryContainer, fill: 1),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurface, height: 1.25),
          ),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.document, required this.checked, required this.onTap});
  final (String, String, String) document;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: EcColors.surfaceLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: checked ? EcColors.secondary : Colors.transparent),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: EcColors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon(document.$1), size: 17, color: EcColors.onSecondaryContainer, fill: 1),
                ),
                const Spacer(),
                Icon(
                  checked ? Symbols.check_circle : Symbols.radio_button_unchecked,
                  size: 18,
                  color: checked ? EcColors.secondary : EcColors.outlineVariant,
                  fill: checked ? 1 : 0,
                ),
              ],
            ),
            const Spacer(),
            Text(
              document.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurface, fontWeight: FontWeight.w700),
            ),
            Text(
              document.$3,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(String name) => switch (name) {
        'verified_user' => Symbols.verified_user,
        'clinical_notes' => Symbols.clinical_notes,
        'receipt_long' => Symbols.receipt_long,
        _ => Symbols.badge,
      };
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.title, this.detail);
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: EcColors.secondary, fill: 1),
          const Spacer(),
          Text(title, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurface)),
          Text(detail, style: EcType.labelSm.copyWith(fontSize: 7.5, color: EcColors.muted)),
        ],
      ),
    );
  }
}
