import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class _AidFeature {
  const _AidFeature(this.icon, this.title, this.detail, {this.color = EcColors.primary});
  final IconData icon;
  final String title;
  final String detail;
  final Color color;
}

class _AidCardData {
  const _AidCardData({
    required this.tag,
    required this.tagTone,
    required this.title,
    required this.agency,
    required this.icon,
    required this.features,
    required this.footerIcon,
    required this.footer,
    required this.action,
    this.columns = 2,
  });

  final String tag;
  final EcTone tagTone;
  final String title;
  final String agency;
  final IconData icon;
  final List<_AidFeature> features;
  final IconData footerIcon;
  final String footer;
  final String action;
  final int columns;
}

class AssistanceScreen extends StatefulWidget {
  const AssistanceScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenProgramme,
    required this.onOpenSos,
  });

  final ValueChanged<int> onNavigateTab;
  final ValueChanged<Programme> onOpenProgramme;
  final VoidCallback onOpenSos;

  @override
  State<AssistanceScreen> createState() => _AssistanceScreenState();
}

class _AssistanceScreenState extends State<AssistanceScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _filter = 'All Aid';

  static const _aidCards = [
    _AidCardData(
      tag: '100% Free • Monthly Refill',
      tagTone: EcTone.green,
      title: 'Free Maintenance Medicine (Libreng Gamot)',
      agency: 'Pasig City Health Office (CHO)',
      icon: Symbols.medication,
      columns: 3,
      features: [
        _AidFeature(Symbols.cardiology, 'Hypertension', 'Amlodipine / Losartan', color: EcColors.error),
        _AidFeature(Symbols.water_drop, 'Diabetes', 'Metformin 500mg', color: EcColors.secondary),
        _AidFeature(Symbols.air, 'Asthma Care', 'Salbutamol Inhaler', color: EcColors.primary),
      ],
      footerIcon: Symbols.location_on,
      footer: '30 Barangay Health Centers',
      action: 'Pick-up Guide',
    ),
    _AidCardData(
      tag: 'Special Grants • Year-Round',
      tagTone: EcTone.lime,
      title: "Mayor's Special Medical Calamity Assistance",
      agency: 'Office of the Mayor • Direct Subsidy',
      icon: Symbols.emergency_share,
      features: [
        _AidFeature(Symbols.bloodtype, 'Dialysis Cycles', 'Full copay aid'),
        _AidFeature(Symbols.vital_signs, 'Chemotherapy', 'Infusion grants', color: EcColors.error),
        _AidFeature(Symbols.orthopedics, 'Ortho Implants', 'Plates & screws', color: EcColors.secondary),
        _AidFeature(Symbols.monitor_heart, 'Pacemaker Units', 'Hardware subsidy'),
      ],
      footerIcon: Symbols.verified,
      footer: 'Pasig Indigency / CSWDO Endorsed',
      action: "Apply at Mayor's Desk",
    ),
    _AidCardData(
      tag: '100% Covered • City Birthing Centers',
      tagTone: EcTone.green,
      title: 'Newborn Screening & Maternal Care',
      agency: 'Pasig Lying-In Network & PCGH',
      icon: Symbols.child_friendly,
      features: [
        _AidFeature(Symbols.colorize, 'ENBS Blood Spot', 'Metabolic Panel'),
        _AidFeature(Symbols.pregnant_woman, 'Prenatal Care', 'Labs & Ultrasound', color: EcColors.secondary),
        _AidFeature(Symbols.medication, 'Maternal Vitamins', 'Iron & Folic Acid'),
        _AidFeature(Symbols.child_friendly, 'Safe Delivery', 'Complete Pack', color: EcColors.tertiary),
      ],
      footerIcon: Symbols.pin_drop,
      footer: '4 Certified Birthing Clinics',
      action: 'View Clinics (4)',
    ),
    _AidCardData(
      tag: 'Senior & PWD Welfare • Quarterly',
      tagTone: EcTone.gray,
      title: 'Senior & PWD Wellness & Mobility Aid',
      agency: 'OSCA & Pasig PDAO Office',
      icon: Symbols.elderly,
      columns: 1,
      features: [
        _AidFeature(Symbols.accessible_forward, 'Wheelchair Grants', ''),
        _AidFeature(Symbols.hearing, 'Hearing Aid Screening', '', color: EcColors.secondary),
        _AidFeature(Symbols.vaccines, 'Flu & Pneumococcal', ''),
        _AidFeature(Symbols.medical_information, 'Spectacles & Vision', '', color: EcColors.error),
      ],
      footerIcon: Symbols.badge,
      footer: 'OSCA / PWD ID Holders',
      action: 'Check Schedule',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final cards = _aidCards
        .where((card) =>
            q.isEmpty ||
            '${card.title} ${card.agency} ${card.tag}'.toLowerCase().contains(q))
        .toList();

    return EcShell(
      title: 'Civic Aid',
      subtitle: 'City of Pasig — Verified Care Portal',
      navIndex: 2,
      onNav: widget.onNavigateTab,
      onSos: widget.onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: EcColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const EcDot(size: 5),
                    const SizedBox(width: 5),
                    Text(
                      'OFFICIAL LGU DIRECTORY',
                      style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurfaceVariant, letterSpacing: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'PASIG HEALTH PORTAL',
                style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Civic Health Assistance', style: EcType.headlineMd.copyWith(fontSize: 22)),
          const SizedBox(height: 3),
          Text(
            'Official City Government health subsidies, medicines, and medical financial aid programmes.',
            style: EcType.bodyMd.copyWith(color: EcColors.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: EcColors.surfaceHighest,
              borderRadius: BorderRadius.circular(12),
              boxShadow: EcShadow.card,
            ),
            child: Row(
              children: [
                const Icon(Symbols.info, size: 18, color: EcColors.primary, fill: 1),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Read-only directory • Applications processed directly at City Hall / LGU desks.',
                    style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurface),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          EcSearch(
            controller: _search,
            hint: 'Search programmes, benefits, or medicine...',
            onChanged: (value) => setState(() => _query = value),
            onFilter: () {},
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final item in [
                  'All Aid (8)',
                  'Hospitalization Grants',
                  'Maintenance Meds',
                  'Senior & PWD Aid',
                  'Maternal Subsidy',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = item),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: _filter == item ? EcColors.primaryContainer : EcColors.surfaceLowest,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: EcShadow.card,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          item,
                          style: EcType.labelMd.copyWith(
                            fontSize: 11,
                            color: _filter == item ? Colors.white : EcColors.onSurface,
                            fontWeight: _filter == item ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _featuredCard(),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: EcColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Symbols.dataset, size: 20, color: Colors.white, fill: 1),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Published Aid Catalog', style: EcType.headlineSm.copyWith(fontSize: 17)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: EcColors.secondaryContainer.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '4 Live',
                            style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'City Government subsidies accessible at local desks',
                      style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: EcColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const EcDot(size: 6),
                    const SizedBox(width: 4),
                    Text('Auto-Updated', style: EcType.labelSm.copyWith(fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final card in cards) ...[
            _aidCard(card),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          _contactDesk(),
          const SizedBox(height: 12),
          _disclaimer(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _featuredCard() {
    return Container(
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140A6B3D),
            blurRadius: 24,
            offset: Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: 8, color: EcColors.tertiaryFixed),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: EcColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const EcDot(size: 5, color: EcColors.ink),
                          const SizedBox(width: 4),
                          Text(
                            'FEATURED CITY PROGRAMME • ACTIVE',
                            style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.ink, letterSpacing: 0.5),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: EcColors.surfaceLow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Symbols.verified, size: 16, color: EcColors.primaryContainer, fill: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Medical Financial Assistance (AICS Health Fund)',
                  style: EcType.headlineSm.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Symbols.account_balance, size: 16, color: EcColors.secondary, fill: 1),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'City Social Welfare and Development Office (CSWDO)',
                        style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 128,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset('assets/images/stitch_2.jpg', fit: BoxFit.cover),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                EcColors.ink.withValues(alpha: 0.1),
                                EcColors.ink.withValues(alpha: 0.25),
                                EcColors.ink.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 10,
                          child: Row(
                            children: [
                              const Icon(Symbols.payments, size: 18, color: EcColors.secondaryContainer, fill: 1),
                              const SizedBox(width: 5),
                              Text(
                                'Subsidy ceiling: ₱50,000',
                                style: EcType.labelMd.copyWith(fontSize: 10, color: Colors.white),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Direct Hospital Billing',
                                  style: EcType.labelSm.copyWith(fontSize: 8, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: EcColors.surfaceLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Symbols.medical_services, size: 15, color: EcColors.primaryContainer, fill: 1),
                          const SizedBox(width: 5),
                          Text(
                            'CORE COVERAGE & DISBURSEMENT',
                            style: EcType.labelSm.copyWith(
                              fontSize: 9,
                              color: EcColors.primaryContainer,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Provides direct payment assistance up to ₱50,000 for emergency hospitalization, diagnostic procedures, hemodialysis cycles, and essential prescription medications.',
                        style: EcType.bodySm.copyWith(fontSize: 11, height: 1.45, color: EcColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _condition(Symbols.badge, 'Registered Pasig resident (Voter\'s ID or Barangay Certificate of Indigency required).'),
                const SizedBox(height: 7),
                _condition(Symbols.event_repeat, 'No deadline published — Ongoing open cycle.', strong: true),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: EcColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.check_circle, size: 13, color: EcColors.secondary, fill: 1),
                          const SizedBox(width: 4),
                          Text(
                            'Verified by CHO • Oct 14, 2024',
                            style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text('Ref: LGU-CSW-042', style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.outline)),
                  ],
                ),
                const SizedBox(height: 12),
                EcPrimaryButton(
                  label: 'View Full Requirements & Desk Locations',
                  icon: Symbols.arrow_forward,
                  height: 48,
                  onTap: () => widget.onOpenProgramme(EcData.featuredProgramme),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _condition(IconData icon, String text, {bool strong = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: EcColors.primary, fill: 1),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: EcType.labelMd.copyWith(
              fontSize: 10,
              color: strong ? EcColors.onSurface : EcColors.onSurfaceVariant,
              fontWeight: strong ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _aidCard(_AidCardData card) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: EcColors.surfaceHigh.withValues(alpha: 0.6)),
        boxShadow: EcShadow.card,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: EcData.tone(card.tagTone).bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        card.tag.toUpperCase(),
                        style: EcType.labelSm.copyWith(
                          fontSize: 8,
                          color: EcData.tone(card.tagTone).fg,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(card.title, style: EcType.headlineSm.copyWith(fontSize: 18)),
                    Text(
                      card.agency,
                      style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: EcData.tone(card.tagTone).bg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(card.icon, size: 22, color: EcData.tone(card.tagTone).fg, fill: 1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _featureGrid(card),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 9),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: EcColors.line)),
            ),
            child: Row(
              children: [
                Icon(card.footerIcon, size: 15, color: EcColors.secondary, fill: 1),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    card.footer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurface),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: EcColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      Text(
                        card.action,
                        style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.primaryContainer),
                      ),
                      const Icon(Symbols.arrow_forward, size: 13, color: EcColors.primaryContainer),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureGrid(_AidCardData card) {
    if (card.columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < card.features.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 7),
            Row(
              children: [
                Expanded(child: _featurePill(card.features[i])),
                const SizedBox(width: 7),
                Expanded(
                  child: i + 1 < card.features.length
                      ? _featurePill(card.features[i + 1])
                      : const SizedBox(),
                ),
              ],
            ),
          ],
        ],
      );
    }
    return GridView.count(
      crossAxisCount: card.columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 7,
      crossAxisSpacing: 7,
      childAspectRatio: card.columns == 3 ? 1.1 : 1.55,
      children: [for (final feature in card.features) _featurePill(feature)],
    );
  }

  Widget _featurePill(_AidFeature feature) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(feature.icon, size: 20, color: feature.color, fill: 1),
          if (feature.detail.isEmpty)
            Text(
              feature.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurface),
            )
          else ...[
            const SizedBox(height: 3),
            Text(
              feature.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurface),
            ),
            Text(
              feature.detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcType.labelSm.copyWith(fontSize: 7, color: EcColors.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _contactDesk() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [EcColors.primaryContainer, EcColors.primary],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x380A6B3D), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -30,
            child: Icon(Symbols.support_agent, size: 140, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: EcColors.secondaryContainer, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'PASIG CITIZEN CARE 24/7 DESK',
                    style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.secondaryContainer, letterSpacing: 0.6),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Toll-Free LGU', style: EcType.labelSm.copyWith(fontSize: 8, color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '8643-1111',
                style: EcType.headlineLg.copyWith(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w800),
              ),
              Text(
                'Extension 520 (Health & Medical Grants)',
                style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onPrimaryContainer),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: EcPrimaryButton(
                      label: 'One-Tap Call Desk',
                      icon: Symbols.call,
                      height: 44,
                      background: EcColors.surfaceLowest,
                      foreground: EcColors.primary,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Symbols.help_outline, size: 17, color: Colors.white),
                        const SizedBox(width: 4),
                        Text('FAQs', style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _disclaimer() {
    const items = [
      (Symbols.money_off, '100% Free', 'Zero Fees'),
      (Symbols.account_balance, 'Direct LGU', 'No Middlemen'),
      (Symbols.lock, 'Read-Only', 'Privacy Safe'),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EcColors.surfaceHigh.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: EcColors.surfaceLowest,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: EcShadow.card,
                    ),
                    child: Column(
                      children: [
                        Icon(items[i].$1, size: 18, color: EcColors.secondary, fill: 1),
                        const SizedBox(height: 4),
                        Text(items[i].$2, style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurface)),
                        Text(items[i].$3, style: EcType.labelSm.copyWith(fontSize: 7, color: EcColors.muted)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Official Pasig City Civic Service Lookup. File applications directly at Pasig City Hall or local Barangay desks.',
            textAlign: TextAlign.center,
            style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.outline, height: 1.3),
          ),
        ],
      ),
    );
  }
}
