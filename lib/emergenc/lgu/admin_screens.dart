import 'package:flutter/material.dart';

import '../data/ec_sample.dart';
import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart' show EcChoiceChip;
import '../widgets/ec_widgets.dart';
import 'lgu_common.dart';

// ---------------------------------------------------------------------------
// Operator-assisted intake
// ---------------------------------------------------------------------------

class LguIntakeScreen extends StatefulWidget {
  const LguIntakeScreen({super.key});

  @override
  State<LguIntakeScreen> createState() => _LguIntakeScreenState();
}

class _LguIntakeScreenState extends State<LguIntakeScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _barangay = TextEditingController(text: 'Poblacion 2');
  final _landmark = TextEditingController(text: 'near the covered court');
  final _note = TextEditingController(text: 'Smoke from the second floor.');
  EcChannel _channel = EcChannel.phone;
  EcCluster _cluster = EcCluster.fire;
  late String _type = _cluster.incidentTypes.first;
  String _severity = 'Critical';
  final Set<String> _help = {'Rescue'};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _barangay.dispose();
    _landmark.dispose();
    _note.dispose();
    super.dispose();
  }

  void _log(EcAppState state) {
    final report = EcReport(
      id: 'EMC-${DateTime.now().millisecondsSinceEpoch % 10000}',
      cluster: _cluster,
      type: _type,
      barangay: _barangay.text,
      landmark: _landmark.text,
      severity: switch (_severity) {
        'Critical' => EcSeverity.critical,
        'Minor' => EcSeverity.minor,
        _ => EcSeverity.major,
      },
      status: EcReportStatus.sent,
      sentAt: DateTime.now(),
      channel: _channel,
      note: _note.text,
      helperNeeded: _help.toList(),
      anonymous: _name.text.trim().isEmpty,
      reporterName: _name.text.trim().isEmpty ? null : _name.text.trim(),
      offices: [_cluster.primaryOffice, ..._cluster.supportOffices],
      updates: const [],
    );
    state.sendReport(report);
    state.setLguSection(EcLguSection.inbox);
    ecSnack(context, 'Caller report logged and routed in this demo.');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        final state = EcScope.of(context);
        final form = _form(context, state);
        final side = _side(context, state);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          children: [
            LguPageHeader(
              title: 'Operator-assisted intake',
              description: 'Log a report for a phone caller · caller details stay minimal · sample form',
              actions: [
                const EcDemoChip(label: 'Demo form'),
                LguSmallButton(
                  label: 'Call controls',
                  icon: Icons.phone_rounded,
                  onPressed: () => ecSnack(
                    context,
                    'Call recording is not part of this preview.',
                  ),
                ),
              ],
            ),
            if (narrow)
              Column(children: [form, const SizedBox(height: 10), side])
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: form),
                  const SizedBox(width: 10),
                  SizedBox(width: 340, child: side),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _form(BuildContext context, EcAppState state) {
    return Column(
      children: [
        EcCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CALLER DETAILS',
                style: EcTheme.eyebrow.copyWith(fontSize: 9),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                        hintText: 'Caller name (optional)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _phone,
                      decoration: const InputDecoration(
                        hintText: 'Callback number',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _barangay,
                decoration: const InputDecoration(
                  hintText: 'Barangay',
                  prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _landmark,
                decoration: const InputDecoration(
                  hintText: 'Landmark',
                  prefixIcon: Icon(Icons.place_outlined, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        EcCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('INCIDENT', style: EcTheme.eyebrow.copyWith(fontSize: 9)),
              const SizedBox(height: 7),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final cluster in EcCluster.values)
                    EcChoiceChip(
                      label: cluster.shortLabel,
                      selected: _cluster == cluster,
                      onTap: () => setState(() {
                        _cluster = cluster;
                        _type = cluster.incidentTypes.first;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final type in _cluster.incidentTypes)
                    EcChoiceChip(
                      label: type,
                      selected: _type == type,
                      onTap: () => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final severity in const ['Critical', 'Major', 'Minor'])
                    EcChoiceChip(
                      label: severity,
                      selected: _severity == severity,
                      onTap: () => setState(() => _severity = severity),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final channel in const [
                    EcChannel.phone,
                    EcChannel.app,
                    EcChannel.sms,
                    EcChannel.messenger,
                    EcChannel.barangay,
                  ])
                    EcChoiceChip(
                      label: channel.label,
                      icon: channel.icon,
                      selected: _channel == channel,
                      onTap: () => setState(() => _channel = channel),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final helper in const [
                    'Rescue',
                    'Ambulance',
                    'Police',
                    'Fire truck',
                    'Evacuation',
                    'Other',
                  ])
                    EcChoiceChip(
                      label: helper,
                      selected: _help.contains(helper),
                      onTap: () => setState(() {
                        if (!_help.remove(helper)) _help.add(helper);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'What did the caller say? Keep it short.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _side(BuildContext context, EcAppState state) {
    return Column(
      children: [
        EcCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ROUTING PREVIEW',
                style: EcTheme.eyebrow.copyWith(fontSize: 9),
              ),
              const SizedBox(height: 8),
              _IntakeLine(label: 'Primary', value: _cluster.primaryOffice),
              const SizedBox(height: 6),
              _IntakeLine(label: 'Backup', value: _cluster.backupOffice),
              const SizedBox(height: 6),
              _IntakeLine(label: 'Severity', value: _severity),
              const SizedBox(height: 6),
              _IntakeLine(
                label: 'Help',
                value: _help.isEmpty ? 'Not specified' : _help.join(' · '),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: LguSmallButton(
                  label: 'Log report and route',
                  icon: Icons.send_rounded,
                  primary: true,
                  onPressed: () => _log(state),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        EcCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CALLER PRIVACY',
                style: EcTheme.eyebrow.copyWith(fontSize: 9),
              ),
              const SizedBox(height: 6),
              const EcBanner(
                kind: EcBannerKind.info,
                icon: Icons.lock_outline_rounded,
                child: Text(
                  'A name is optional. The caller can stay anonymous. Only the assigned office sees the callback number in this demo.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IntakeLine extends StatelessWidget {
  const _IntakeLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 9)),
        ),
        Expanded(
          child: Text(
            value,
            style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
          ),
        ),
      ],
    );
  }
}

class LguOfficesScreen extends StatelessWidget {
  const LguOfficesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 880;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          children: [
            LguPageHeader(
              title: 'Offices & contacts',
              description: 'Manage the office directory, heads and on-call placeholders · sample data',
              actions: [
                const EcDemoChip(label: 'Demo directory'),
                LguSmallButton(
                  label: 'Add office',
                  icon: Icons.add_rounded,
                  primary: true,
                  onPressed: () =>
                      ecSnack(context, 'Add office is a design placeholder.'),
                ),
              ],
            ),
            _officeKpis(narrow),
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LguSearchField(
                  hint: 'Search office, head, or cluster.',
                  width: narrow ? 210 : 290,
                ),
                LguFilterDropdown(
                  value: 'All levels',
                  items: const ['All levels', 'LGU', 'National'],
                  onChanged: (_) {},
                ),
                Text(
                  'Numbers shown as [set by LGU]',
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ],
            ),
            const SizedBox(height: 9),
            if (narrow)
              Column(
                children: [
                  for (final office in EcSample.offices)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OfficeCard(office: office),
                    ),
                ],
              )
            else
              EcCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _officeHeader(),
                    for (var i = 0; i < EcSample.offices.length; i++) ...[
                      _officeRow(context, EcSample.offices[i], narrow: false),
                      if (i != EcSample.offices.length - 1)
                        const Divider(height: 1, color: EcColors.line2),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing ${EcSample.offices.length} sample offices · on-call numbers set by the LGU',
                    style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      ecSnack(context, 'Export is a design placeholder.'),
                  icon: const Icon(Icons.download_rounded, size: 13),
                  label: const Text('Export list'),
                ),
              ],
            ),
            const SizedBox(height: 2),
            const EcBanner(
              kind: EcBannerKind.info,
              icon: Icons.info_outline_rounded,
              child: Text(
                'Demo only: no real office numbers are shown. Every local field is a placeholder set by the LGU.',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _officeKpis(bool narrow) {
    const cards = <Widget>[
      LguKpiCard(
        label: 'Active offices',
        value: '8',
        sub: 'sample directory',
        icon: Icons.account_balance_rounded,
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
      ),
      LguKpiCard(
        label: 'LGU offices',
        value: '6',
        sub: 'city departments',
        icon: Icons.location_city_rounded,
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
      ),
      LguKpiCard(
        label: 'On-call gaps',
        value: '4',
        sub: 'sample flags',
        icon: Icons.phone_missed_rounded,
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      LguKpiCard(
        label: 'Restricted office',
        value: '1',
        sub: 'CSWDO',
        icon: Icons.lock_outline_rounded,
        color: EcColors.violet,
        soft: EcColors.violetSoft,
      ),
    ];
    if (!narrow) {
      return Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            Expanded(child: cards[i]),
            if (i != cards.length - 1) const SizedBox(width: 8),
          ],
        ],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 8),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 8),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }

  Widget _officeHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: const Color(0xFFF8FBF9),
      child: const Row(
        children: [
          Expanded(flex: 24, child: _Header('Office')),
          Expanded(flex: 8, child: _Header('Level')),
          Expanded(flex: 15, child: _Header('Head position')),
          Expanded(flex: 13, child: _Header('Cluster')),
          Expanded(flex: 14, child: _Header('On-call')),
          SizedBox(width: 66, child: _Header('Status')),
          SizedBox(width: 46),
        ],
      ),
    );
  }

  Widget _officeRow(
    BuildContext context,
    Map<String, dynamic> office, {
    required bool narrow,
  }) {
    final cluster = office['cluster'] as EcCluster;
    final status = office['status'] as String;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 24,
            child: Row(
              children: [
                EcClusterIcon(cluster, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        office['name'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 10),
                      ),
                      Text(
                        office['head'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 8.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 8,
            child: Text(
              office['level'] as String,
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ),
          Expanded(
            flex: 15,
            child: Text(
              office['head'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ),
          Expanded(
            flex: 13,
            child: Text(
              cluster.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ),
          Expanded(
            flex: 14,
            child: Text(
              office['oncall'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 8.5),
            ),
          ),
          SizedBox(
            width: 66,
            child: EcTag(
              label: status,
              color: status == 'Active'
                  ? EcColors.emerald700
                  : status == 'Restricted'
                  ? EcColors.violet
                  : EcColors.amber800,
              soft: status == 'Active'
                  ? EcColors.emerald50
                  : status == 'Restricted'
                  ? EcColors.violetSoft
                  : EcColors.amberSoft,
              fontSize: 7,
            ),
          ),
          SizedBox(
            width: 46,
            child: Align(
              alignment: Alignment.centerRight,
              child: LguSmallButton(
                label: 'Edit',
                onPressed: () =>
                    ecSnack(context, 'Edit office is a design placeholder.'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficeCard extends StatelessWidget {
  const _OfficeCard({required this.office});
  final Map<String, dynamic> office;

  @override
  Widget build(BuildContext context) {
    final cluster = office['cluster'] as EcCluster;
    final status = office['status'] as String;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080D2A1B),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcClusterIcon(cluster, size: 34),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      office['name'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    Text(
                      office['head'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              EcTag(
                label: status,
                color: status == 'Active'
                    ? EcColors.emerald700
                    : status == 'Restricted'
                    ? EcColors.violet
                    : EcColors.amber800,
                soft: status == 'Active'
                    ? EcColors.emerald50
                    : status == 'Restricted'
                    ? EcColors.violetSoft
                    : EcColors.amberSoft,
                fontSize: 7.5,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              EcTag(
                label: '${office['level']}',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                fontSize: 7.5,
              ),
              EcTag(
                label: cluster.shortLabel,
                color: cluster.color,
                soft: cluster.soft,
                fontSize: 7.5,
              ),
              EcTag(
                label: 'On-call ${office['oncall']}',
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                fontSize: 7.5,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 12, color: EcColors.muted),
              const SizedBox(width: 4),
              Text(
                'Contact number set by LGU',
                style: EcTheme.tiny.copyWith(fontSize: 8.5),
              ),
              const Spacer(),
              LguSmallButton(
                label: 'Edit',
                onPressed: () =>
                    ecSnack(context, 'Edit office is a design placeholder.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontFamily: EcTheme.buttonFamily,
        fontSize: 6.5,
        fontWeight: FontWeight.w600,
        letterSpacing: .5,
        color: EcColors.muted2,
      ),
    );
  }
}
// ---------------------------------------------------------------------------
// Routing matrix
// ---------------------------------------------------------------------------

class LguRoutingScreen extends StatefulWidget {
  const LguRoutingScreen({super.key});

  @override
  State<LguRoutingScreen> createState() => _LguRoutingScreenState();
}

class _LguRoutingScreenState extends State<LguRoutingScreen> {
  static const _types = [
    'Building fire',
    'Rescue needed',
    'Flooding',
    'Earthquake',
    'Road crash',
    'Power line down',
    'Crime in progress',
    'Medical emergency',
    'Child welfare concern',
  ];
  static const _offices = [
    'BFP',
    'PNP',
    'Health',
    'CDRRMO',
    'Engineer',
    'CSWDO',
    'Barangay',
  ];
  static const _defaults = [
    ['P', 'S', 'S', 'S', '-', '-', 'S'],
    ['P', 'S', 'S', 'E', 'S', '-', 'S'],
    ['S', 'S', 'S', 'P', 'S', '-', 'S'],
    ['S', 'S', 'S', 'P', 'S', '-', 'S'],
    ['S', 'P', 'S', 'S', 'S', '-', '-'],
    ['S', 'S', '-', 'S', 'P', '-', '-'],
    ['-', 'P', 'S', '-', '-', 'S', 'S'],
    ['S', 'S', 'P', 'S', '-', '-', 'S'],
    ['-', 'S', 'S', '-', '-', 'P', 'S'],
  ];

  late final Map<String, String> _cells = {
    for (var row = 0; row < _types.length; row++)
      for (var col = 0; col < _offices.length; col++)
        '$row-$col': _defaults[row][col],
  };

  void _toggle(int row, int col) {
    final key = '$row-$col';
    const order = ['P', 'S', 'E', '-'];
    final current = _cells[key] ?? '-';
    _cells[key] = order[(order.indexOf(current) + 1) % order.length];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        final matrix = _matrixCard();
        final side = _sidePanel(context);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          children: [
            LguPageHeader(
              title: 'Routing Matrix',
              description: 'Incident type → office role · click a cell to cycle Primary / Supporting / Escalation',
              actions: [
                const EcDemoChip(label: 'Demo grid'),
                LguSmallButton(
                  label: 'Reset',
                  icon: Icons.refresh_rounded,
                  onPressed: () => setState(() {
                    for (var r = 0; r < _types.length; r++) {
                      for (var c = 0; c < _offices.length; c++) {
                        _cells['$r-$c'] = _defaults[r][c];
                      }
                    }
                  }),
                ),
                LguSmallButton(
                  label: 'Publish changes',
                  icon: Icons.check_rounded,
                  primary: true,
                  onPressed: () => ecSnack(
                    context,
                    'Publish is a design placeholder; no routing rules are saved.',
                  ),
                ),
              ],
            ),
            if (narrow)
              Column(children: [matrix, const SizedBox(height: 10), side])
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: matrix),
                  const SizedBox(width: 10),
                  SizedBox(width: 288, child: side),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _matrixCard() {
    return LguPanel(
      title: 'Cluster routing rules',
      icon: Icons.grid_view_rounded,
      meta: const Text(
        'P = primary · S = supporting · E = escalation',
        style: TextStyle(
          fontFamily: EcTheme.bodyFamily,
          fontSize: 7,
          color: EcColors.muted,
        ),
      ),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 650,
              child: Column(
                children: [
                  Container(
                    height: 40,
                    color: const Color(0xFFF8FBF9),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 180,
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _Header('Incident type'),
                            ),
                          ),
                        ),
                        for (final office in _offices)
                          SizedBox(
                            width: 66,
                            child: Center(child: _Header(office)),
                          ),
                      ],
                    ),
                  ),
                  for (var row = 0; row < _types.length; row++)
                    Container(
                      height: 34,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: EcColors.line2),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180,
                            child: Row(
                              children: [
                                const SizedBox(width: 10),
                                Icon(
                                  _iconsForType(row),
                                  size: 11,
                                  color: EcColors.muted,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _types[row],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EcTheme.smallStrong.copyWith(
                                      fontSize: 8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (var col = 0; col < _offices.length; col++)
                            SizedBox(
                              width: 66,
                              child: Center(child: _matrixCell(row, col)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: const BoxDecoration(
              color: Color(0xFFFBFDFC),
              border: Border(top: BorderSide(color: EcColors.line2)),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: const [
                _Legend(
                  color: EcColors.emerald50,
                  border: EcColors.emerald200,
                  label: 'Primary',
                ),
                SizedBox(width: 9),
                _Legend(
                  color: EcColors.blueSoft,
                  border: EcColors.blueLine,
                  label: 'Supporting',
                ),
                SizedBox(width: 9),
                _Legend(
                  color: EcColors.amberSoft,
                  border: EcColors.amberLine,
                  label: 'Escalation',
                ),
                SizedBox(width: 9),
                _Legend(
                  color: Color(0xFFF8FBF9),
                  border: Color(0xFFEDF2EE),
                  label: 'None',
                ),
                Spacer(),
                Text(
                  'Edits are local to this preview',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 7,
                    color: EcColors.muted2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconsForType(int row) {
    return switch (row) {
      0 || 1 => Icons.local_fire_department_rounded,
      2 || 3 => Icons.thunderstorm_rounded,
      4 || 5 => Icons.traffic_rounded,
      6 => Icons.shield_rounded,
      7 => Icons.medical_services_rounded,
      _ => Icons.volunteer_activism_rounded,
    };
  }

  Widget _matrixCell(int row, int col) {
    final value = _cells['$row-$col'] ?? '-';
    final (bg, border, fg) = switch (value) {
      'P' => (EcColors.emerald50, EcColors.emerald200, EcColors.emerald800),
      'S' => (EcColors.blueSoft, EcColors.blueLine, EcColors.blue800),
      'E' => (EcColors.amberSoft, EcColors.amberLine, EcColors.amber800),
      _ => (
        const Color(0xFFF8FBF9),
        const Color(0xFFEDF2EE),
        const Color(0xFFC0CDC4),
      ),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: () => _toggle(row, col),
      child: Container(
        width: 38,
        height: 23,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: border),
        ),
        child: Text(
          value == '-' ? '—' : value,
          style: TextStyle(
            fontFamily: EcTheme.buttonFamily,
            fontSize: 7.5,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }

  Widget _sidePanel(BuildContext context) {
    return Column(
      children: [
        LguPanel(
          title: 'Selected route',
          icon: Icons.alt_route_rounded,
          meta: const Text(
            'Building fire',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ruleRow('Primary office', 'BFP'),
              const SizedBox(height: 7),
              const Text('Backup sequence', style: EcTheme.tiny),
              const SizedBox(height: 4),
              Wrap(
                spacing: 3,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: const [
                  EcTag(
                    label: 'BFP',
                    color: EcColors.emerald700,
                    soft: EcColors.emerald50,
                    fontSize: 7,
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 9,
                    color: EcColors.muted2,
                  ),
                  EcTag(
                    label: 'CDRRMO',
                    color: EcColors.amber800,
                    soft: EcColors.amberSoft,
                    fontSize: 7,
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 9,
                    color: EcColors.muted2,
                  ),
                  EcTag(
                    label: 'PNP',
                    color: EcColors.blue800,
                    soft: EcColors.blueSoft,
                    fontSize: 7,
                  ),
                ],
              ),
              const SizedBox(height: 7),
              const Text('Supporting offices copied', style: EcTheme.tiny),
              const SizedBox(height: 4),
              Wrap(
                spacing: 3,
                runSpacing: 3,
                children: const [
                  EcTag(
                    label: 'PNP',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'Health',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'CDRRMO',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'Barangay',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 10,
                    color: EcColors.amber800,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Escalation timer',
                    style: EcTheme.tiny.copyWith(fontSize: 7.5),
                  ),
                  const Spacer(),
                  Text(
                    '[set by LGU]',
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 7.5,
                      color: EcColors.amber800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Acknowledgment windows',
          icon: Icons.schedule_rounded,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              _timerField('Primary'),
              _timerField('Supporting'),
              _timerField('Backup 1'),
              _timerField('Backup 2'),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Auto-escalate on miss',
                      style: TextStyle(
                        fontFamily: EcTheme.bodyFamily,
                        fontSize: 7.5,
                        color: EcColors.muted,
                      ),
                    ),
                  ),
                  Switch(value: true, onChanged: (_) {}),
                ],
              ),
              const EcBanner(
                kind: EcBannerKind.warn,
                icon: Icons.info_outline_rounded,
                child: Text(
                  'Timers are placeholders. The LGU sets the real response windows; the prototype does not claim a service level.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9EC),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: EcColors.amberLine),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.campaign_rounded,
                    size: 12,
                    color: EcColors.amber800,
                  ),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Large-incident escalation · Provincial DRRMO',
                      style: TextStyle(
                        fontFamily: EcTheme.headingFamily,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: EcColors.amber800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Thresholds are set by the LGU. Manual requests stay available to the EOC.',
                style: EcTheme.tiny.copyWith(
                  fontSize: 7,
                  color: const Color(0xFF8A5A20),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'Reports ≥',
                    style: TextStyle(fontSize: 7, color: Color(0xFF8A5A20)),
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Container(
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: EcColors.amberLine),
                      ),
                      child: Text(
                        '[set by LGU]',
                        style: EcTheme.tiny.copyWith(fontSize: 6.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Casualties ≥',
                    style: TextStyle(fontSize: 7, color: Color(0xFF8A5A20)),
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Container(
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: EcColors.amberLine),
                      ),
                      child: Text(
                        '[set by LGU]',
                        style: EcTheme.tiny.copyWith(fontSize: 6.5),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ruleRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
        ),
        Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 8)),
      ],
    );
  }

  Widget _timerField(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
          ),
          Container(
            width: 80,
            height: 24,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: EcColors.canvasAlt,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: EcColors.line),
            ),
            child: Text(
              '[set by LGU]',
              style: EcTheme.tiny.copyWith(fontSize: 6.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.border,
    required this.label,
  });
  final Color color;
  final Color border;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 6.5)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Analytics
// ---------------------------------------------------------------------------

class LguAnalyticsScreen extends StatelessWidget {
  const LguAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Reports & Analytics',
          description: 'Cabadbaran City · 1–20 November 2026 · sample data only · targets and response windows [set by LGU]',
          actions: [
            LguSmallButton(
              label: 'Nov 1–20, 2026',
              icon: Icons.calendar_month_rounded,
              onPressed: () =>
                  ecSnack(context, 'Date filter is a design placeholder.'),
            ),
            LguSmallButton(
              label: 'Export',
              icon: Icons.download_rounded,
              primary: true,
              onPressed: () => ecSnack(
                context,
                'Export is a design placeholder. No CSV is generated.',
              ),
            ),
          ],
        ),
        const Row(
          children: [
            Expanded(
              child: LguKpiCard(
                label: 'Reports received',
                value: '202',
                sub: 'across all channels · sample',
                icon: Icons.description_rounded,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Open reports',
                value: '22',
                sub: '4 unacknowledged',
                icon: Icons.schedule_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Median acknowledgment',
                value: '[set by LGU]',
                sub: 'target shown when configured',
                icon: Icons.check_circle_rounded,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'False reports',
                value: '6',
                sub: 'flagged for abuse review',
                icon: Icons.flag_rounded,
                color: EcColors.red700,
                soft: EcColors.redSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LguPanel(
                title: 'Reports by cluster',
                icon: Icons.grid_view_rounded,
                meta: const EcDemoChip(),
                padding: const EdgeInsets.all(11),
                child: Column(
                  children: const [
                    _HBar(
                      label: 'Medical',
                      value: 72,
                      max: 72,
                      color: EcColors.med,
                    ),
                    _HBar(
                      label: 'Fire & Rescue',
                      value: 48,
                      max: 72,
                      color: EcColors.fire,
                    ),
                    _HBar(
                      label: 'Peace & Order',
                      value: 31,
                      max: 72,
                      color: EcColors.peace,
                    ),
                    _HBar(
                      label: 'Disaster & Weather',
                      value: 24,
                      max: 72,
                      color: EcColors.disaster,
                    ),
                    _HBar(
                      label: 'Road & Hazards',
                      value: 18,
                      max: 72,
                      color: EcColors.road,
                    ),
                    _HBar(
                      label: 'Welfare & Protection',
                      value: 9,
                      max: 72,
                      color: EcColors.welfare,
                    ),
                    SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Total = 202 reports · sample data · not real statistics',
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 7,
                          color: EcColors.muted2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: LguPanel(
                title: 'Reports by barangay',
                icon: Icons.pin_drop_rounded,
                meta: const EcDemoChip(),
                padding: const EdgeInsets.all(11),
                child: SizedBox(
                  height: 180,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      _VBar(label: 'Pob. 2', value: 31, max: 34),
                      _VBar(label: 'Sanghan', value: 24, max: 34),
                      _VBar(label: 'Bay-ang', value: 19, max: 34),
                      _VBar(label: 'Comagascas', value: 16, max: 34),
                      _VBar(label: 'Del Pilar', value: 13, max: 34),
                      _VBar(label: 'La Union', value: 10, max: 34),
                      _VBar(label: 'Mahaba', value: 8, max: 34),
                      _VBar(label: 'Tolosa', value: 7, max: 34),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LguPanel(
                title: 'Acknowledgment time distribution',
                icon: Icons.schedule_rounded,
                meta: const Text(
                  'sample · minutes',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 7,
                    color: EcColors.muted,
                  ),
                ),
                padding: const EdgeInsets.all(11),
                child: Column(
                  children: const [
                    _HBar(
                      label: '< 5 min',
                      value: 42,
                      max: 44,
                      color: EcColors.emerald500,
                    ),
                    _HBar(
                      label: '5–15 min',
                      value: 31,
                      max: 44,
                      color: EcColors.emerald500,
                    ),
                    _HBar(
                      label: '15–30 min',
                      value: 18,
                      max: 44,
                      color: EcColors.amber,
                    ),
                    _HBar(
                      label: '30–60 min',
                      value: 9,
                      max: 44,
                      color: EcColors.amber,
                    ),
                    _HBar(
                      label: '> 60 min',
                      value: 4,
                      max: 44,
                      color: EcColors.red,
                    ),
                    SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Targets [set by LGU] · figures are sample data',
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 7,
                          color: EcColors.muted2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: LguPanel(
                title: 'Resolution & false reports',
                icon: Icons.insights_rounded,
                meta: const EcDemoChip(),
                padding: const EdgeInsets.all(11),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 104,
                          height: 104,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              colors: [
                                EcColors.emerald600,
                                EcColors.emerald600,
                                EcColors.amber,
                                EcColors.red,
                                EcColors.red,
                              ],
                              stops: [0, .86, .86, .97, 1],
                            ),
                          ),
                        ),
                        Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '202',
                              style: TextStyle(
                                fontFamily: EcTheme.buttonFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: EcColors.ink,
                              ),
                            ),
                            Text(
                              'sample',
                              style: TextStyle(
                                fontFamily: EcTheme.bodyFamily,
                                fontSize: 6.5,
                                color: EcColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _LegendLine(
                            color: EcColors.emerald600,
                            label: 'Resolved',
                            value: '174',
                          ),
                          _LegendLine(
                            color: EcColors.amber,
                            label: 'Open',
                            value: '22',
                          ),
                          _LegendLine(
                            color: EcColors.red,
                            label: 'False',
                            value: '6',
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Illustrative only',
                            style: TextStyle(
                              fontFamily: EcTheme.bodyFamily,
                              fontSize: 6.5,
                              color: EcColors.muted2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        EcBanner(
          kind: EcBannerKind.offline,
          icon: Icons.info_outline_rounded,
          child: const Text(
            'Sample data: these charts are illustrative only. No real statistics, response times, or partner numbers are claimed. The LGU configures targets, reporting periods, and exports.',
          ),
        ),
      ],
    );
  }
}

class _HBar extends StatelessWidget {
  const _HBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 7.5),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value / max,
                minHeight: 7,
                backgroundColor: const Color(0xFFEFF5F1),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 24,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: EcTheme.tiny.copyWith(fontSize: 7.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _VBar extends StatelessWidget {
  const _VBar({required this.label, required this.value, required this.max});
  final String label;
  final int value;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('$value', style: EcTheme.tiny.copyWith(fontSize: 6.5)),
            const SizedBox(height: 2),
            Container(
              height: 118 * (value / max),
              decoration: const BoxDecoration(
                color: EcColors.emerald500,
                borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 5.8),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendLine extends StatelessWidget {
  const _LegendLine({
    required this.color,
    required this.label,
    required this.value,
  });
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
          ),
          Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 7.5)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Barangay Lite
// ---------------------------------------------------------------------------

class LguBarangayScreen extends StatelessWidget {
  const LguBarangayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Barangay Lite',
          description: 'Simplified field view for barangay captains and tanods · Brgy. Sanghan · sample data',
          actions: [
            const EcTag(
              label: 'Offline-ready',
              icon: Icons.wifi_off_rounded,
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
              fontSize: 7.5,
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            ),
            LguSmallButton(
              label: 'Barangay settings',
              icon: Icons.tune_rounded,
              onPressed: () => ecSnack(
                context,
                'Barangay settings are a design placeholder.',
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 900;
            final phone = _litePhone(context);
            final info = _liteInfo(context);
            if (narrow) {
              return Column(
                children: [phone, const SizedBox(height: 10), info],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 390, child: phone),
                const SizedBox(width: 14),
                Expanded(child: info),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _litePhone(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120D2A1B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F8548), Color(0xFF08522D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const EcLogo(size: 25, radius: 7),
                    const SizedBox(width: 6),
                    const Text(
                      'BARANGAY LITE · SAMPLE',
                      style: TextStyle(
                        fontFamily: EcTheme.buttonFamily,
                        fontSize: 6.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .7,
                        color: Color(0xFFBCE0CB),
                      ),
                    ),
                    const Spacer(),
                    EcTag(
                      label: 'Offline',
                      icon: Icons.wifi_off_rounded,
                      color: Colors.white,
                      soft: Colors.white.withValues(alpha: .14),
                      borderColor: Colors.white.withValues(alpha: .18),
                      fontSize: 6.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Brgy. Sanghan',
                  style: EcTheme.h2.copyWith(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 1),
                const Text(
                  'Cabadbaran City · captain & tanod view',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 8,
                    color: Color(0xFFC5E5D3),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: EcColors.line)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _liteTab('New', true),
                _liteTab('Forwarded', false),
                _liteTab('Closed', false),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              children: [
                _liteCard(
                  context,
                  cluster: EcCluster.fire,
                  title: 'Grass fire · near farm road',
                  subtitle: 'Reported via SMS · approximate location · no personal info shown.',
                  status: 'New · 4 min',
                ),
                _liteCard(
                  context,
                  cluster: EcCluster.medical,
                  title: 'Medical · elder needs help',
                  subtitle:
                      'Nearest landmark only. Call 911 if life is at risk.',
                  status: 'New · 7 min',
                ),
                _liteCard(
                  context,
                  cluster: EcCluster.road,
                  title: 'Fallen tree · road blocked',
                  subtitle: 'No injuries reported. Barangay tanod can clear with tools.',
                  status: 'New · 12 min',
                ),
                InkWell(
                  onTap: () => ecSnack(
                    context,
                    'File-a-report form is a design placeholder.',
                  ),
                  child: Container(
                    height: 34,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: EcColors.emerald50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: EcColors.emerald300,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 12,
                          color: EcColors.emerald700,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'File a report for a resident',
                          style: TextStyle(
                            fontFamily: EcTheme.buttonFamily,
                            fontSize: 7.5,
                            fontWeight: FontWeight.w600,
                            color: EcColors.emerald700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _liteTab(String label, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Container(
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? EcColors.emerald600 : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: EcTheme.buttonFamily,
            fontSize: 8,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? EcColors.emerald700 : EcColors.muted,
          ),
        ),
      ),
    );
  }

  Widget _liteCard(
    BuildContext context, {
    required EcCluster cluster,
    required String title,
    required String subtitle,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080D2A1B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcClusterIcon(cluster, size: 24),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9),
                ),
              ),
              EcTag(
                label: status,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                fontSize: 6,
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: LguSmallButton(
                  label: 'Acknowledge',
                  icon: Icons.check_rounded,
                  primary: true,
                  onPressed: () =>
                      ecSnack(context, 'Acknowledged in this demo.'),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: LguSmallButton(
                  label: 'Forward',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => ecSnack(
                    context,
                    'Forwarded to the LGU office in this demo.',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _liteInfo(BuildContext context) {
    return Column(
      children: [
        LguPanel(
          title: 'What this view is for',
          icon: Icons.info_outline_rounded,
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Barangay captains and tanods see a simplified inbox for their own barangay. They can acknowledge, forward to the right LGU office, or file a report on behalf of a resident.',
                style: EcTheme.small.copyWith(fontSize: 8.5, height: 1.5),
              ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: const [
                  EcTag(
                    label: 'Acknowledge',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'Forward',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'File for resident',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                  EcTag(
                    label: 'Offline queue',
                    color: EcColors.muted,
                    soft: EcColors.canvasAlt,
                    fontSize: 7,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Quick actions',
          icon: Icons.bolt_rounded,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              _quickAction(
                context,
                Icons.check_circle_rounded,
                'Acknowledge all new',
                '3 reports · sample',
                () => ecSnack(
                  context,
                  'Bulk acknowledge is a design placeholder.',
                ),
              ),
              _quickAction(
                context,
                Icons.arrow_forward_rounded,
                'Forward to LGU office',
                'Choose BFP, RHU, Engineering…',
                () =>
                    ecSnack(context, 'Forward queue is a design placeholder.'),
              ),
              _quickAction(
                context,
                Icons.add_rounded,
                'File a report for a resident',
                'Assisted intake · with consent',
                () => ecSnack(
                  context,
                  'Resident report form is a design placeholder.',
                ),
              ),
              _quickAction(
                context,
                Icons.phone_rounded,
                'Call 911',
                'Always available, even offline',
                () => showCall911Dialog(context),
                red: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        EcBanner(
          kind: EcBannerKind.info,
          icon: Icons.wifi_off_rounded,
          child: const Text(
            'Low-signal behavior. Actions queue on the device. The barangay sees a clear "pending sync" state; the office receives the action once the queue clears.',
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Escalation path',
          icon: Icons.sync_rounded,
          padding: const EdgeInsets.all(11),
          child: Column(
            children: const [
              EcTimeline(
                steps: [
                  EcTimelineStep(
                    title: 'Barangay receives report',
                    subtitle: 'SMS / app / citizen at the desk.',
                    time: 'Now',
                    state: EcStepState.done,
                  ),
                  EcTimelineStep(
                    title: 'Barangay acknowledges',
                    subtitle: 'Or forwards to the primary office.',
                    time: '[set]',
                    state: EcStepState.now,
                  ),
                  EcTimelineStep(
                    title: 'No action → LGU escalation',
                    subtitle: 'The Command Center sees the same timer.',
                    time: '[set]',
                    state: EcStepState.pending,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickAction(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool red = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              icon,
              size: 13,
              color: red ? EcColors.red700 : EcColors.emerald700,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 8.5),
                  ),
                  Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7)),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 13,
              color: EcColors.muted2,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Access
// ---------------------------------------------------------------------------

class LguAccessScreen extends StatelessWidget {
  const LguAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Access & Privacy',
          description: 'Role permissions and restricted-access rules for Welfare & Protection reports',
          actions: [
            LguSmallButton(
              label: 'Preview restricted report',
              icon: Icons.visibility_outlined,
              onPressed: () {
                final welfare = state.inboxReports.firstWhere(
                  (r) => r.cluster == EcCluster.welfare,
                );
                state.setSelectedInbox(welfare);
              },
            ),
            LguSmallButton(
              label: 'Save rules',
              icon: Icons.check_rounded,
              primary: true,
              onPressed: () =>
                  ecSnack(context, 'Access changes saved in this demo.'),
            ),
          ],
        ),
        const EcBanner(
          kind: EcBannerKind.violet,
          icon: Icons.lock_outline_rounded,
          child: Text(
            'Restricted-access defaults. Welfare & Protection reports are hidden from the general office inbox. Sensitive details are redacted until an authorized user opens the case with a logged reason. Child cases notify CSWDO and PNP WCPD immediately.',
          ),
        ),
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 900;
            final left = LguPanel(
              title: 'Who can view Welfare & Protection',
              icon: Icons.groups_rounded,
              meta: const Text(
                'Role matrix',
                style: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 7,
                  color: EcColors.muted,
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                children: const [
                  _AccessRole('CSWDO Director', 'Full case view', true, true),
                  _AccessRole('CSWDO caseworker', 'Full case view', true, true),
                  _AccessRole(
                    'PNP Women & Children Desk',
                    'Read + update',
                    true,
                    true,
                  ),
                  _AccessRole('EOC Commander', 'Status only', false, false),
                  _AccessRole('Other office staff', 'No access', false, false),
                  _AccessRole('LGU Admin', 'Metadata only', false, false),
                ],
              ),
            );
            final right = LguPanel(
              title: 'Role permissions',
              icon: Icons.key_rounded,
              meta: const Text(
                'Office vs EOC vs Admin',
                style: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 7,
                  color: EcColors.muted,
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                children: const [
                  _PermissionRow('View all clusters', 'EOC', true),
                  _PermissionRow('View own office reports', 'Office', true),
                  _PermissionRow('Acknowledge & update status', 'Office', true),
                  _PermissionRow('Mark false report', 'Office + review', true),
                  _PermissionRow('Edit offices & routing', 'Admin', true),
                  _PermissionRow(
                    'View restricted welfare details',
                    'Restricted',
                    false,
                  ),
                ],
              ),
            );
            if (narrow) {
              return Column(children: [left, const SizedBox(height: 9), right]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 9),
                Expanded(child: right),
              ],
            );
          },
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Restricted-access log',
          icon: Icons.assignment_rounded,
          meta: const Text(
            'Every opening records a reason',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
          child: Column(
            children: const [
              _AuditRow(
                '09:40 AM',
                'J. Cruz opened EMC-2396 · reason: “Child welfare follow-up”',
                'CSWDO',
              ),
              _AuditRow(
                '09:21 AM',
                'R. Lim opened EMC-2388 · reason: “WCPD coordination”',
                'PNP WCPD',
              ),
              _AuditRow(
                '08:58 AM',
                'EOC viewed status only for EMC-2396 · no details shown',
                'EOC',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccessRole extends StatelessWidget {
  const _AccessRole(this.role, this.subtitle, this.details, this.reason);
  final String role;
  final String subtitle;
  final bool details;
  final bool reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(role, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7)),
              ],
            ),
          ),
          const Expanded(flex: 8, child: Text('Details')),
          _check(details),
          const SizedBox(width: 10),
          const Expanded(flex: 8, child: Text('Reason')),
          _check(reason),
        ],
      ),
    );
  }

  Widget _check(bool value) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: value ? EcColors.emerald600 : const Color(0xFFF1F5F2),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Icon(
        value ? Icons.check_rounded : Icons.close_rounded,
        size: 9,
        color: value ? Colors.white : EcColors.muted2,
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow(this.title, this.tag, this.allowed);
  final String title;
  final String tag;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: EcTheme.smallStrong.copyWith(fontSize: 8),
            ),
          ),
          EcTag(
            label: tag,
            color: tag == 'Restricted' ? EcColors.violet : EcColors.blue800,
            soft: tag == 'Restricted' ? EcColors.violetSoft : EcColors.blueSoft,
            fontSize: 6,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
          const SizedBox(width: 7),
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 13,
            color: allowed ? EcColors.emerald600 : EcColors.muted2,
          ),
        ],
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow(this.time, this.action, this.who);
  final String time;
  final String action;
  final String who;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(time, style: EcTheme.tiny.copyWith(fontSize: 7)),
          ),
          Expanded(
            child: Text(action, style: EcTheme.tiny.copyWith(fontSize: 8)),
          ),
          EcTag(
            label: who,
            color: EcColors.muted,
            soft: EcColors.canvasAlt,
            fontSize: 6,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Abuse log
// ---------------------------------------------------------------------------

class LguAbuseScreen extends StatelessWidget {
  const LguAbuseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Abuse Log',
          description: 'Repeat false-report flags by phone number or device · warn or block · sample data only',
          actions: [
            LguFilterDropdown(
              value: 'All statuses',
              items: const ['All statuses', 'Warned', 'Blocked'],
              onChanged: (_) {},
            ),
            LguSmallButton(
              label: 'Export',
              icon: Icons.download_rounded,
              onPressed: () =>
                  ecSnack(context, 'Abuse log export is a design placeholder.'),
            ),
          ],
        ),
        const Row(
          children: [
            Expanded(
              child: LguKpiCard(
                label: 'Repeat flags',
                value: '9',
                sub: 'sample',
                icon: Icons.flag_rounded,
                color: EcColors.red700,
                soft: EcColors.redSoft,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Warnings sent',
                value: '4',
                sub: 'sample',
                icon: Icons.warning_amber_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Blocked devices',
                value: '2',
                sub: 'sample',
                icon: Icons.block_rounded,
                color: EcColors.ink2,
                soft: EcColors.canvasAlt,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 900;
            final table = LguPanel(
              title: 'Flagged numbers & devices',
              icon: Icons.list_alt_rounded,
              meta: const EcDemoChip(label: 'Masked · sample'),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < EcSample.abuseLog.length; i++) ...[
                    _abuseRow(context, EcSample.abuseLog[i]),
                    if (i != EcSample.abuseLog.length - 1)
                      const Divider(height: 1, color: EcColors.line2),
                  ],
                ],
              ),
            );
            final side = Column(
              children: [
                LguPanel(
                  title: 'How flags work',
                  icon: Icons.shield_rounded,
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'A flag is added when an office marks a report false or duplicate, or when the same phone/device sends repeated reports for the same resolved incident. Thresholds are [set by LGU].',
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 8,
                          height: 1.5,
                          color: EcColors.muted,
                        ),
                      ),
                      SizedBox(height: 8),
                      EcTimeline(
                        steps: [
                          EcTimelineStep(
                            title: 'First flag',
                            subtitle: 'Office marks false. No block.',
                            time: 'Auto',
                            state: EcStepState.done,
                          ),
                          EcTimelineStep(
                            title: 'Repeated flag',
                            subtitle:
                                'Warning issued; reporting still allowed.',
                            time: '[set]',
                            state: EcStepState.now,
                          ),
                          EcTimelineStep(
                            title: 'Block',
                            subtitle: 'Manual review. 911 is never blocked.',
                            time: 'Review',
                            state: EcStepState.alert,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                const EcBanner(
                  kind: EcBannerKind.warn,
                  icon: Icons.warning_amber_rounded,
                  child: Text(
                    'Safety guardrail. A block must never prevent access to 911 or a life-threatening report. The citizen app keeps the 911 call bar visible in every state.',
                  ),
                ),
              ],
            );
            if (narrow) {
              return Column(children: [table, const SizedBox(height: 9), side]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: table),
                const SizedBox(width: 9),
                Expanded(flex: 4, child: side),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Identifiers are masked and sample only. A signal outage can look like a repeated false report.',
          style: EcTheme.tiny.copyWith(fontSize: 7.5),
        ),
      ],
    );
  }

  Widget _abuseRow(BuildContext context, Map<String, dynamic> entry) {
    final status = entry['status'] as String;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['id'] as String,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9),
                ),
                Text(
                  '${entry['device']} · ${entry['reports']} reports',
                  style: EcTheme.tiny.copyWith(fontSize: 7),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 10,
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: i < (entry['flags'] as int)
                          ? ((entry['flags'] as int) >= 3
                                ? EcColors.red
                                : EcColors.amber)
                          : const Color(0xFFE3ECE6),
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 3),
                Text(
                  '${entry['flags']}',
                  style: EcTheme.tiny.copyWith(fontSize: 7),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(
              entry['last'] as String,
              style: EcTheme.tiny.copyWith(fontSize: 7),
            ),
          ),
          EcTag(
            label: status,
            color: status == 'Blocked'
                ? EcColors.red700
                : status == 'Clear'
                ? EcColors.emerald700
                : EcColors.amber800,
            soft: status == 'Blocked'
                ? EcColors.redSoft
                : status == 'Clear'
                ? EcColors.emerald50
                : EcColors.amberSoft,
            fontSize: 6,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
          const SizedBox(width: 5),
          LguSmallButton(
            label: status == 'Blocked' ? 'Review' : 'Warn',
            onPressed: () =>
                ecSnack(context, 'Abuse action is a design placeholder.'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// After-action report
// ---------------------------------------------------------------------------

class LguAfterActionScreen extends StatelessWidget {
  const LguAfterActionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'After-Action Report · EMC-2408',
          description: 'Auto-generated summary for Mayor / LDRRMC review · sample incident · export is a placeholder',
          actions: [
            const EcDemoChip(label: 'Sample report'),
            LguSmallButton(
              label: 'Export PDF',
              icon: Icons.download_rounded,
              onPressed: () =>
                  ecSnack(context, 'PDF export is a design placeholder.'),
            ),
            LguSmallButton(
              label: 'Mark ready',
              icon: Icons.check_rounded,
              primary: true,
              onPressed: () =>
                  ecSnack(context, 'Marked ready for review in this demo.'),
            ),
          ],
        ),
        const Row(
          children: [
            Expanded(
              child: LguKpiCard(
                label: 'Reports merged',
                value: '3',
                sub: 'same incident · sample',
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Offices involved',
                value: '4',
                sub: 'BFP · PNP · Health · EOC',
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Acknowledgment',
                value: '[set by LGU]',
                sub: 'target / actual',
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Resolution',
                value: '[set by LGU]',
                sub: 'target / actual',
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 900;
            final left = Column(
              children: [
                LguPanel(
                  title: 'Timeline',
                  icon: Icons.schedule_rounded,
                  meta: const EcDemoChip(label: 'Demo ack'),
                  padding: const EdgeInsets.all(11),
                  child: const Column(
                    children: [
                      _AaRow(
                        '9:41 AM',
                        'Report sent',
                        'Citizen app · anonymous · Poblacion 2',
                        'Channel',
                      ),
                      _AaRow(
                        '9:42 AM',
                        'Acknowledged by BFP',
                        'Duty officer · Demo',
                        'Ack',
                      ),
                      _AaRow(
                        '9:45 AM',
                        'En route',
                        'BFP unit · sample',
                        'Status',
                      ),
                      _AaRow(
                        '9:58 AM',
                        'On scene',
                        'BFP + PNP · sample',
                        'Status',
                      ),
                      _AaRow(
                        '10:24 AM',
                        'Resolved',
                        'Fire out; no casualties reported in this sample',
                        'Closed',
                      ),
                      _AaRow(
                        '10:31 AM',
                        'After-action generated',
                        'Auto-summary for review · Demo',
                        'Draft',
                      ),
                    ],
                  ),
                ),
                LguPanel(
                  title: 'Offices involved',
                  icon: Icons.groups_rounded,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final office in const [
                        [
                          'BFP Cabadbaran Fire Station',
                          'Primary',
                          'Demo · 9:42',
                          'Demo · 9:58',
                        ],
                        [
                          'PNP City Police Station',
                          'Support',
                          'Demo · 9:43',
                          'Demo · 9:58',
                        ],
                        ['City Health Office / EMS', 'Support', 'Pending', '—'],
                        ['CDRRMO Cabadbaran', 'Backup', 'Not needed', '—'],
                      ])
                        _aaOffice(office),
                    ],
                  ),
                ),
              ],
            );
            final right = Column(
              children: [
                LguPanel(
                  title: 'Auto-generated narrative',
                  icon: Icons.edit_note_rounded,
                  meta: const EcDemoChip(label: 'Editable draft'),
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'On 20 November, a building fire was reported in Poblacion 2 through the EmergenC app. The report was routed to BFP Cabadbaran Fire Station as primary, with PNP, City Health Office/EMS, and CDRRMO copied. BFP acknowledged, responded, and reported the fire resolved.\n\nThis summary is assembled from the report timeline. Times, acknowledgments, and targets are sample data or placeholders set by the LGU. It is not an official finding.',
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 8.5,
                          height: 1.65,
                          color: EcColors.ink2,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextField(
                        maxLines: 2,
                        style: EcTheme.small.copyWith(fontSize: 8.5),
                        decoration: const InputDecoration(
                          hintText: 'Add a review note for the Mayor / LDRRMC…',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                LguPanel(
                  title: 'Review checklist',
                  icon: Icons.check_circle_rounded,
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    children: const [
                      _PermissionRow('Timeline reconciled', 'Review', true),
                      _PermissionRow(
                        'Response times verified',
                        'Targets',
                        true,
                      ),
                      _PermissionRow(
                        'Restricted details excluded',
                        'Privacy',
                        true,
                      ),
                      _PermissionRow(
                        'Ready for Mayor / LDRRMC',
                        'Sign-off',
                        false,
                      ),
                    ],
                  ),
                ),
                LguPanel(
                  title: 'Sign-off',
                  icon: Icons.draw_rounded,
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    children: [
                      Row(
                        children: const [
                          Expanded(child: _SignatureLine('Incident Commander')),
                          SizedBox(width: 12),
                          Expanded(
                            child: _SignatureLine('LDRRMC Chair / Mayor'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const EcBanner(
                        kind: EcBannerKind.offline,
                        icon: Icons.info_outline_rounded,
                        child: Text(
                          'Signature and PDF export are design placeholders. No document is produced.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            if (narrow) {
              return Column(children: [left, const SizedBox(height: 9), right]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: left),
                const SizedBox(width: 9),
                Expanded(flex: 5, child: right),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _aaOffice(List<String> data) {
    final pending = data[2] == 'Pending';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        children: [
          Expanded(
            flex: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data[0], style: EcTheme.smallStrong.copyWith(fontSize: 8)),
                Text(data[1], style: EcTheme.tiny.copyWith(fontSize: 7)),
              ],
            ),
          ),
          Expanded(
            flex: 10,
            child: EcTag(
              label: data[2],
              color: pending ? EcColors.amber800 : EcColors.emerald700,
              soft: pending ? EcColors.amberSoft : EcColors.emerald50,
              fontSize: 6,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(data[3], style: EcTheme.tiny.copyWith(fontSize: 7)),
          ),
        ],
      ),
    );
  }
}

class _AaRow extends StatelessWidget {
  const _AaRow(this.time, this.title, this.subtitle, this.tag);
  final String time;
  final String title;
  final String subtitle;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(time, style: EcTheme.tiny.copyWith(fontSize: 7)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 8)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7)),
              ],
            ),
          ),
          EcTag(
            label: tag,
            color: EcColors.muted,
            soft: EcColors.canvasAlt,
            fontSize: 6,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
        ],
      ),
    );
  }
}

class _SignatureLine extends StatelessWidget {
  const _SignatureLine(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 3),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFB9C9BE))),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: EcTheme.tiny.copyWith(fontSize: 7),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class LguSettingsScreen extends StatefulWidget {
  const LguSettingsScreen({super.key});

  @override
  State<LguSettingsScreen> createState() => _LguSettingsScreenState();
}

class _LguSettingsScreenState extends State<LguSettingsScreen> {
  int _tab = 0;
  bool _sms = true;
  bool _inApp = true;
  bool _email = false;
  bool _supporting = true;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Settings',
          description: 'Notifications, privacy & retention, and the audit trail · Cabadbaran City workspace',
          actions: [
            const EcDemoChip(label: 'Demo workspace'),
            LguSmallButton(
              label: 'Save changes',
              icon: Icons.check_rounded,
              primary: true,
              onPressed: () =>
                  ecSnack(context, 'Settings saved in this preview only.'),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            SizedBox(
              width: 176,
              child: LguKpiCard(
                label: 'Channels',
                value: '3',
                sub: 'SMS · in-app · support',
                icon: Icons.notifications_active_rounded,
                color: EcColors.emerald700,
                soft: EcColors.emerald50,
              ),
            ),
            SizedBox(
              width: 176,
              child: LguKpiCard(
                label: 'Retention',
                value: '[LGU]',
                sub: 'policy placeholder',
                icon: Icons.storage_rounded,
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
              ),
            ),
            SizedBox(
              width: 176,
              child: LguKpiCard(
                label: 'Audit events',
                value: '12',
                sub: 'today · sample',
                icon: Icons.assignment_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
              ),
            ),
            SizedBox(
              width: 176,
              child: LguKpiCard(
                label: 'Demo roles',
                value: '4',
                sub: 'scoped workspaces',
                icon: Icons.groups_rounded,
                color: EcColors.violet,
                soft: EcColors.violetSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 190,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: EcColors.line),
                ),
                child: Column(
                  children: [
                    _settingsTab(
                      0,
                      Icons.notifications_rounded,
                      'Notifications',
                    ),
                    _settingsTab(
                      1,
                      Icons.lock_outline_rounded,
                      'Privacy & retention',
                    ),
                    _settingsTab(2, Icons.assignment_rounded, 'Audit log'),
                    _settingsTab(
                      3,
                      Icons.layers_rounded,
                      'Integrations',
                      external: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: switch (_tab) {
                0 => _notifications(context),
                1 => _privacy(context),
                2 => _audit(context),
                _ => _integrationsLink(context, state),
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _settingsTab(
    int index,
    IconData icon,
    String label, {
    bool external = false,
  }) {
    final selected = _tab == index;
    return InkWell(
      onTap: () {
        if (external) {
          EcScope.of(context).setLguSection(EcLguSection.integrations);
        } else {
          setState(() => _tab = index);
        }
      },
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald50 : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? EcColors.emerald700 : EcColors.muted2,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? EcColors.emerald800 : EcColors.muted,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 12,
              color: EcColors.muted2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _notifications(BuildContext context) {
    return LguPanel(
      title: 'Notification channels',
      icon: Icons.notifications_rounded,
      meta: const Text(
        'Per office role',
        style: TextStyle(
          fontFamily: EcTheme.bodyFamily,
          fontSize: 7,
          color: EcColors.muted,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
      child: Column(
        children: [
          _settingSwitch(
            Icons.sms_rounded,
            'SMS to on-call numbers',
            'New reports, escalations, and critical severity. Numbers [set by LGU].',
            _sms,
            (value) => setState(() => _sms = value),
          ),
          _settingSwitch(
            Icons.notifications_active_rounded,
            'In-app alerts',
            'Desktop notifications and the unacknowledged queue.',
            _inApp,
            (value) => setState(() => _inApp = value),
          ),
          _settingSwitch(
            Icons.public_rounded,
            'Email digest',
            'Daily summary to office heads. Email addresses are placeholders.',
            _email,
            (value) => setState(() => _email = value),
          ),
          _settingSwitch(
            Icons.groups_rounded,
            'Notify supporting offices',
            'Copy non-restricted reports to supporting offices immediately.',
            _supporting,
            (value) => setState(() => _supporting = value),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: EcBanner(
              kind: EcBannerKind.offline,
              icon: Icons.info_outline_rounded,
              child: Text(
                'Notification delivery is not wired in this design preview. No SMS or email is sent.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _privacy(BuildContext context) {
    return LguPanel(
      title: 'Privacy & retention',
      icon: Icons.lock_outline_rounded,
      meta: const EcDemoChip(label: 'Restricted cases'),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      child: Column(
        children: [
          _infoSetting(
            Icons.storage_rounded,
            'Report retention',
            'Retention period is configured by the LGU and shown in the citizen privacy notice.',
            '[set by LGU]',
          ),
          _infoSetting(
            Icons.person_search_rounded,
            'Anonymous reporting',
            'Citizens can always send a report without a name or phone number.',
            'Always on',
          ),
          _infoSetting(
            Icons.volunteer_activism_rounded,
            'Welfare & Protection default redaction',
            'Hide sensitive details until an authorized user opens the case.',
            'On',
          ),
          _infoSetting(
            Icons.delete_outline_rounded,
            'Citizen history deletion',
            'Citizens can delete local history; the LGU keeps its legal record per retention policy.',
            'Policy',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: EcBanner(
              kind: EcBannerKind.warn,
              icon: Icons.info_outline_rounded,
              child: Text(
                'Retention values are placeholders. The LGU defines the actual period in the data ownership agreement.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _audit(BuildContext context) {
    return LguPanel(
      title: 'Audit log',
      icon: Icons.assignment_rounded,
      meta: const Text(
        'Last sample events',
        style: TextStyle(
          fontFamily: EcTheme.bodyFamily,
          fontSize: 7,
          color: EcColors.muted,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      child: Column(
        children: const [
          _AuditRow(
            '09:42 AM',
            'R. Santos acknowledged report EMC-2408',
            'BFP',
          ),
          _AuditRow(
            '09:40 AM',
            'J. Cruz opened restricted case EMC-2396',
            'CSWDO',
          ),
          _AuditRow(
            '09:36 AM',
            'System escalated EMC-2409 to backup CDRRMO',
            'Auto',
          ),
          _AuditRow(
            '09:31 AM',
            'M. Lim changed routing rule · Flooding',
            'Admin',
          ),
          _AuditRow(
            '09:20 AM',
            'R. Santos added an internal note to EMC-2402',
            'BFP',
          ),
          _AuditRow(
            '09:12 AM',
            'S. Reyes exported the daily inbox list',
            'BFP',
          ),
        ],
      ),
    );
  }

  Widget _integrationsLink(BuildContext context, EcAppState state) {
    return LguPanel(
      title: 'Integrations & data',
      icon: Icons.layers_rounded,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage the SMS / Messenger gateway, 911 log import, data ownership, and restricted-access rules.',
            style: EcTheme.small.copyWith(fontSize: 9),
          ),
          const SizedBox(height: 10),
          LguSmallButton(
            label: 'Open integrations',
            icon: Icons.arrow_forward_rounded,
            primary: true,
            onPressed: () => state.setLguSection(EcLguSection.integrations),
          ),
        ],
      ),
    );
  }

  Widget _settingSwitch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: EcColors.canvasAlt,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 13, color: EcColors.emerald700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7.2)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _infoSetting(
    IconData icon,
    String title,
    String subtitle,
    String trailing,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: EcColors.canvasAlt,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 13, color: EcColors.emerald700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7.2)),
              ],
            ),
          ),
          EcTag(
            label: trailing,
            color: EcColors.muted,
            soft: EcColors.canvasAlt,
            fontSize: 6.5,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Integrations
// ---------------------------------------------------------------------------

class LguIntegrationsScreen extends StatelessWidget {
  const LguIntegrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Integrations & Data',
          description: 'Channel connections, 911 log import, data ownership, and restricted-access rules',
          actions: [
            const EcDemoChip(label: 'Placeholders'),
            LguSmallButton(
              label: 'Request integration',
              icon: Icons.add_rounded,
              primary: true,
              onPressed: () => ecSnack(
                context,
                'Integration request is a design placeholder.',
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 900;
            final cards = [
              _integrationCard(
                context,
                icon: Icons.download_rounded,
                title: '911 log import',
                body: 'Import a daily 911 call log for reconciliation. Fields and cadence are set by the LGU.',
                status: 'Not connected',
                child: _dropzone(),
              ),
              _integrationCard(
                context,
                icon: Icons.sms_rounded,
                title: 'SMS & Messenger gateway',
                body: 'Citizen messages arrive with a channel tag and the same routing rules.',
                status: 'Placeholder',
                iconColor: EcColors.blue800,
                iconSoft: EcColors.blueSoft,
                child: Column(
                  children: [
                    _pair('SMS sender ID', '[set by LGU]'),
                    _pair('Messenger page', '[set by LGU]'),
                    _pair('Web form domain', 'emergenc.gov.ph'),
                  ],
                ),
              ),
              _integrationCard(
                context,
                icon: Icons.storage_rounded,
                title: 'Data ownership',
                body: 'Citizen report data is owned by the LGU, not by the software provider.',
                status: 'LGU-owned',
                statusColor: EcColors.emerald700,
                statusSoft: EcColors.emerald50,
                child: Column(
                  children: const [
                    _PairLine('Hosting', 'Philippines · placeholder region'),
                    _PairLine('Retention period', '[set by LGU]'),
                    _PairLine('Data processing agreement', '[set by LGU]'),
                    _PairLine('Export / portability', 'Office + city-wide'),
                  ],
                ),
              ),
              _integrationCard(
                context,
                icon: Icons.lock_outline_rounded,
                title: 'Restricted-access rules',
                body: 'Who can open Welfare & Protection reports.',
                status: 'Rules active',
                statusColor: EcColors.violet,
                statusSoft: EcColors.violetSoft,
                iconColor: EcColors.violet,
                iconSoft: EcColors.violetSoft,
                child: Column(
                  children: const [
                    _RuleLine(
                      'CSWDO Director + caseworkers',
                      'Full case view · logged',
                      true,
                    ),
                    _RuleLine(
                      'PNP Women & Children Desk',
                      'Child cases · read + update',
                      true,
                    ),
                    _RuleLine(
                      'EOC Commander',
                      'Status only · no details',
                      true,
                    ),
                    _RuleLine('Other offices', 'No access', false),
                  ],
                ),
              ),
            ];
            if (narrow) {
              return Column(
                children: [
                  cards[0],
                  const SizedBox(height: 9),
                  cards[1],
                  const SizedBox(height: 9),
                  cards[2],
                  const SizedBox(height: 9),
                  cards[3],
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 9),
                    Expanded(child: cards[1]),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[2]),
                    const SizedBox(width: 9),
                    Expanded(child: cards[3]),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Data processing & residency',
          icon: Icons.key_rounded,
          meta: const Text(
            'Placeholder configuration',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.all(11),
          child: Row(
            children: const [
              Expanded(
                child: _KvBlock(
                  'Workspace owner',
                  'Cabadbaran City LGU',
                  'Sample workspace',
                ),
              ),
              Expanded(
                child: _KvBlock(
                  'Primary hosting',
                  'Philippines',
                  'Region [set by LGU]',
                ),
              ),
              Expanded(
                child: _KvBlock(
                  'Retention',
                  '[set by LGU]',
                  'Legal record + audit',
                ),
              ),
              Expanded(
                child: _KvBlock(
                  'Subprocessors',
                  '[set by LGU]',
                  'Listed in the DPA',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _integrationCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
    required String status,
    required Widget child,
    Color iconColor = EcColors.emerald700,
    Color iconSoft = EcColors.emerald50,
    Color statusColor = EcColors.muted,
    Color statusSoft = EcColors.canvasAlt,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconSoft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 14, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: EcTheme.smallStrong.copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 1),
                    Text(body, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
                  ],
                ),
              ),
              EcTag(
                label: status,
                color: statusColor,
                soft: statusSoft,
                fontSize: 6,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              ),
            ],
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }

  Widget _dropzone() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: EcColors.canvasAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: EcColors.line),
      ),
      child: Column(
        children: const [
          Icon(Icons.download_rounded, size: 16, color: EcColors.emerald700),
          SizedBox(height: 2),
          Text(
            'Drop a CSV / XLSX file or browse',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7,
              color: EcColors.muted,
            ),
          ),
          SizedBox(height: 3),
          EcTag(
            label: 'Placeholder · no file is read',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            fontSize: 6,
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
        ],
      ),
    );
  }

  Widget _pair(String label, String value) {
    return _PairLine(label, value);
  }
}

class _PairLine extends StatelessWidget {
  const _PairLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
          ),
          Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 7.5)),
        ],
      ),
    );
  }
}

class _RuleLine extends StatelessWidget {
  const _RuleLine(this.label, this.subtitle, this.allowed);
  final String label;
  final String subtitle;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: EcTheme.smallStrong.copyWith(fontSize: 7.5)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 6.5)),
              ],
            ),
          ),
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 12,
            color: allowed ? EcColors.emerald600 : EcColors.muted2,
          ),
        ],
      ),
    );
  }
}

class _KvBlock extends StatelessWidget {
  const _KvBlock(this.label, this.value, this.sub);
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: EcTheme.buttonFamily,
            fontSize: 6,
            fontWeight: FontWeight.w600,
            letterSpacing: .4,
            color: EcColors.muted2,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 8)),
        Text(sub, style: EcTheme.tiny.copyWith(fontSize: 6.5)),
      ],
    );
  }
}
