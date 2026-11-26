import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';
import 'section_kit.dart';

/// Workspace settings, access and integrations live on one screen because they
/// are all "how this desk is configured". Splitting them into three sidebar
/// entries made the navigation longer without making the work clearer.
class LguWebSettingsScreen extends StatefulWidget {
  const LguWebSettingsScreen({super.key});

  @override
  State<LguWebSettingsScreen> createState() => _LguWebSettingsScreenState();
}

class _LguWebSettingsScreenState extends State<LguWebSettingsScreen> {
  String _tab = 'Workspace';
  bool _sampleMode = true;
  bool _deskAlerts = true;
  bool _escalationAlerts = true;
  bool _digest = false;
  bool _reauth = true;
  bool _maskNames = true;
  bool _watermark = false;

  static const _tabs = ['Workspace', 'Privacy', 'Integrations'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
      children: [
        WebPageHero(
          eyebrow: 'Settings',
          title: 'One workspace,\nplainly arranged.',
          subtitle:
              'Who this desk is, what it keeps, and what it connects to. '
              'Everything here is a sample switch for the design preview.',
          chips: [
            const LguWebChip(
              label: 'SAMPLE WORKSPACE',
              color: EcColors.emerald900,
              soft: Colors.white,
              fontSize: 8,
            ),
            const LguWebChip(
              label: 'ADMIN',
              color: EcColors.emerald900,
              soft: EcColors.lime,
              fontSize: 7.5,
            ),
            WebDot(color: EcColors.lime, size: 8),
          ],
          actions: [
            WebHeroAction(
              label: 'Save changes',
              icon: Icons.check_rounded,
              lime: true,
              onTap: () => ecSnack(context, 'Sample settings saved.'),
            ),
            WebHeroAction(
              label: 'Audit log',
              icon: Icons.receipt_long_rounded,
              onTap: () => ecSnack(context, 'Sample audit log opened.'),
            ),
            WebHeroAction(
              label: 'Switch role',
              icon: Icons.swap_horiz_rounded,
              onTap: () =>
                  ecSnack(context, 'Use the role menu in the top bar.'),
            ),
          ],
          metric: 'DEMO',
          metricLabel: 'workspace mode',
          metricCaption: 'No live dispatch · sample data only',
          lottie: 'shield',
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            WebSegmented(
              options: _tabs,
              value: _tab,
              onChanged: (value) => setState(() => _tab = value),
              fontSize: 9.5,
            ),
            Text(
              'Cabadbaran City · pilot workspace',
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              'Privacy' => _privacy(),
              'Integrations' => _integrations(),
              _ => _workspace(),
            },
          ),
        ),
        const SizedBox(height: 12),
        const WebNote(
          icon: Icons.info_outline_rounded,
          text:
              'Design preview only. Nothing here writes to a server, sends a '
              'message or changes a real LGU workspace.',
        ),
      ],
    );
  }

  Widget _workspace() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final identity = const _IdentityPanel();
            final notifications = _NotificationsPanel(
              deskAlerts: _deskAlerts,
              escalationAlerts: _escalationAlerts,
              digest: _digest,
              onDesk: (value) => setState(() => _deskAlerts = value),
              onEscalation: (value) =>
                  setState(() => _escalationAlerts = value),
              onDigest: (value) => setState(() => _digest = value),
            );
            if (constraints.maxWidth < 900) {
              return Column(
                children: [identity, const SizedBox(height: 12), notifications],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: identity),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: notifications),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        _DemoDataPanel(
          sampleMode: _sampleMode,
          onMode: (value) => setState(() => _sampleMode = value),
          onReset: () => ecSnack(context, 'Sample data restored.'),
          onDelete: () => ecSnack(context, 'Sample history deleted.'),
        ),
      ],
    );
  }

  Widget _privacy() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final guardrails = _GuardrailPanel(
              reauth: _reauth,
              maskNames: _maskNames,
              watermark: _watermark,
              onReauth: (value) => setState(() => _reauth = value),
              onMask: (value) => setState(() => _maskNames = value),
              onWatermark: (value) => setState(() => _watermark = value),
            );
            if (constraints.maxWidth < 900) {
              return Column(
                children: [
                  const _RetentionPanel(),
                  const SizedBox(height: 12),
                  guardrails,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: const _RetentionPanel()),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: guardrails),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        const _AccessLogPanel(),
      ],
    );
  }

  Widget _integrations() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final connectors = const _ConnectorPanel();
            final exports = const _ExportPanel();
            if (constraints.maxWidth < 900) {
              return Column(
                children: [connectors, const SizedBox(height: 12), exports],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: connectors),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: exports),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        const _SyncPanel(),
      ],
    );
  }
}

class _IdentityPanel extends StatelessWidget {
  const _IdentityPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Workspace identity',
      meta: 'Shown on exports and advisories',
      trailing: const WebTag(label: 'PILOT', color: EcColors.emerald700),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF052E1C), Color(0xFF0A4B30)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cabadbaran City',
                        style: EcTheme.smallStrong.copyWith(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Agusan del Norte · pilot workspace',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 8,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const WebRowTile(
            icon: Icons.badge_rounded,
            title: 'EOC workspace',
            subtitle: 'Sample owner: CDRRMO Cabadbaran',
            dense: true,
          ),
          const SizedBox(height: 7),
          const WebRowTile(
            icon: Icons.schedule_rounded,
            title: 'Day shift 06:00 – 18:00',
            subtitle: 'Night shift 18:00 – 06:00 · sample',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
          ),
          const SizedBox(height: 7),
          const WebRowTile(
            icon: Icons.language_rounded,
            title: 'English · Cebuano',
            subtitle: 'Sample advisory languages',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Edit identity',
              icon: Icons.edit_rounded,
              onPressed: () =>
                  ecSnack(context, 'Sample identity editor opened.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsPanel extends StatelessWidget {
  const _NotificationsPanel({
    required this.deskAlerts,
    required this.escalationAlerts,
    required this.digest,
    required this.onDesk,
    required this.onEscalation,
    required this.onDigest,
  });

  final bool deskAlerts;
  final bool escalationAlerts;
  final bool digest;
  final ValueChanged<bool> onDesk;
  final ValueChanged<bool> onEscalation;
  final ValueChanged<bool> onDigest;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Notifications',
      meta: 'What this desk is pinged about',
      trailing: const WebTag(
        label: 'SAMPLE',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        children: [
          _SettingRow(
            title: 'New report on this desk',
            detail: 'A quiet ping when a case is routed here.',
            value: deskAlerts,
            onChanged: onDesk,
          ),
          _SettingRow(
            title: 'Escalation to this desk',
            detail: 'A louder ping when a backup window opens.',
            value: escalationAlerts,
            onChanged: onEscalation,
          ),
          _SettingRow(
            title: 'Daily digest at 06:00',
            detail: 'One summary of the sample overnight shift.',
            value: digest,
            onChanged: onDigest,
          ),
          const SizedBox(height: 10),
          const WebNote(
            icon: Icons.notifications_off_outlined,
            text:
                'Quiet hours are set by the LGU. This preview does not schedule '
                'real notifications.',
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 10)),
                Text(detail, style: EcTheme.tiny.copyWith(fontSize: 8)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Transform.scale(
            scale: .72,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: EcColors.emerald600,
              inactiveTrackColor: EcColors.borderStrong,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoDataPanel extends StatelessWidget {
  const _DemoDataPanel({
    required this.sampleMode,
    required this.onMode,
    required this.onReset,
    required this.onDelete,
  });

  final bool sampleMode;
  final ValueChanged<bool> onMode;
  final VoidCallback onReset;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Demo data',
      meta: 'This workspace exists for design review',
      trailing: const WebTag(label: 'SAFE', color: EcColors.emerald700),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SettingRow(
            title: 'Keep sample mode visible',
            detail: 'Shows the DEMO marker in the top bar and exports.',
            value: sampleMode,
            onChanged: onMode,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LguWebAction(
                label: 'Restore sample data',
                icon: Icons.restore_rounded,
                onPressed: onReset,
              ),
              LguWebAction(
                label: 'Clear sample history',
                icon: Icons.delete_outline_rounded,
                danger: true,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RetentionPanel extends StatelessWidget {
  const _RetentionPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Retention',
      meta: 'How long a sample record lives',
      trailing: const WebTag(
        label: 'POLICY',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
      ),
      child: Column(
        children: const [
          _RetentionRow(
            label: 'Case report',
            value: '90 days',
            note: 'Then archived and de-identified',
            progress: .82,
            color: EcColors.emerald600,
          ),
          SizedBox(height: 10),
          _RetentionRow(
            label: 'Call recording',
            value: '30 days',
            note: 'Transcript kept without audio',
            progress: .54,
            color: EcColors.blue800,
          ),
          SizedBox(height: 10),
          _RetentionRow(
            label: 'Audit log',
            value: '1 year',
            note: 'Read-only after 90 days',
            progress: .96,
            color: EcColors.violet,
          ),
          SizedBox(height: 10),
          _RetentionRow(
            label: 'Restricted welfare file',
            value: '7 years',
            note: 'CSWDO only · manual review',
            progress: 1,
            color: EcColors.sos,
          ),
        ],
      ),
    );
  }
}

class _RetentionRow extends StatelessWidget {
  const _RetentionRow({
    required this.label,
    required this.value,
    required this.note,
    required this.progress,
    required this.color,
  });

  final String label;
  final String value;
  final String note;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
              ),
            ),
            WebTag(
              label: value,
              color: color,
              soft: color.withValues(alpha: .10),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: EcColors.mint,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 3),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(note, style: EcTheme.tiny.copyWith(fontSize: 8)),
        ),
      ],
    );
  }
}

class _GuardrailPanel extends StatelessWidget {
  const _GuardrailPanel({
    required this.reauth,
    required this.maskNames,
    required this.watermark,
    required this.onReauth,
    required this.onMask,
    required this.onWatermark,
  });

  final bool reauth;
  final bool maskNames;
  final bool watermark;
  final ValueChanged<bool> onReauth;
  final ValueChanged<bool> onMask;
  final ValueChanged<bool> onWatermark;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Guardrails',
      meta: 'Extra care for restricted files',
      trailing: const WebTag(
        label: 'DEMO',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        children: [
          _SettingRow(
            title: 'Re-authenticate for restricted files',
            detail: 'Second step before opening a welfare case.',
            value: reauth,
            onChanged: onReauth,
          ),
          _SettingRow(
            title: 'Mask reporter names',
            detail: 'Show initials unless the desk owns the case.',
            value: maskNames,
            onChanged: onMask,
          ),
          _SettingRow(
            title: 'Watermark exports',
            detail: 'Stamp the requester and the sample notice.',
            value: watermark,
            onChanged: onWatermark,
          ),
          const SizedBox(height: 8),
          const WebNote(
            icon: Icons.lock_outline_rounded,
            text: 'Welfare and protection cases stay with CSWDO and the PNP WCPD.',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
          ),
        ],
      ),
    );
  }
}

class _AccessLogPanel extends StatelessWidget {
  const _AccessLogPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Recent access',
      meta: 'Sample audit trail',
      trailing: const WebTag(label: 'LIVE SAMPLE', color: EcColors.emerald700),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.visibility_rounded,
            title: 'EOC lead opened case #A-1042',
            subtitle: 'Fire · Poblacion 2 · 2 minutes ago',
            dense: true,
            trailing: WebTag(label: 'READ', color: EcColors.emerald700),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.lock_open_rounded,
            title: 'CSWDO opened a restricted file',
            subtitle: 'Welfare · re-authenticated · 9 minutes ago',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
            trailing: WebTag(
              label: 'RESTRICTED',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.file_download_rounded,
            title: 'Audit export requested',
            subtitle: 'Admin · waiting for a second sample approver',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            dense: true,
            trailing: WebTag(
              label: 'PENDING',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _Connector {
  const _Connector({
    required this.name,
    required this.detail,
    required this.state,
    required this.sync,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String name;
  final String detail;
  final String state;
  final String sync;
  final IconData icon;
  final Color color;
  final Color soft;
}

class _ConnectorPanel extends StatelessWidget {
  const _ConnectorPanel();

  static const _connectors = [
    _Connector(
      name: 'SMS gateway',
      detail: 'Citizen reports and advisories',
      state: 'Connected',
      sync: '12s ago',
      icon: Icons.sms_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    _Connector(
      name: '911 CAD relay',
      detail: 'Sample handoff for emergencies',
      state: 'Connected',
      sync: '40s ago',
      icon: Icons.emergency_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    _Connector(
      name: 'Weather feed',
      detail: 'Rainfall and river level samples',
      state: 'Degraded',
      sync: '18m ago',
      icon: Icons.cloud_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    _Connector(
      name: 'City GIS',
      detail: 'Barangay boundaries and shelters',
      state: 'Connected',
      sync: '3m ago',
      icon: Icons.map_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    _Connector(
      name: 'Radio bridge',
      detail: 'Sample desk transmissions',
      state: 'Connected',
      sync: '1m ago',
      icon: Icons.radio_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Connectors',
      meta: 'What this workspace talks to',
      trailing: const WebTag(label: '5 SAMPLE', color: EcColors.emerald700),
      child: Column(
        children: [
          for (var i = 0; i < _connectors.length; i++) ...[
            _ConnectorRow(connector: _connectors[i]),
            if (i != _connectors.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ConnectorRow extends StatelessWidget {
  const _ConnectorRow({required this.connector});

  final _Connector connector;

  @override
  Widget build(BuildContext context) {
    final ok = connector.state == 'Connected';
    final color = ok ? EcColors.emerald700 : EcColors.amber800;
    final soft = ok ? EcColors.mint : EcColors.amberSoft;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: connector.soft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(connector.icon, size: 15, color: connector.color),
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
                        connector.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                      ),
                    ),
                    WebTag(
                      label: connector.state.toUpperCase(),
                      color: color,
                      soft: soft,
                      fontSize: 6.5,
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  '${connector.detail} · synced ${connector.sync}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Manage',
            style: EcTheme.tiny.copyWith(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: EcColors.emerald700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportPanel extends StatelessWidget {
  const _ExportPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Data exports',
      meta: 'Sample workspace files',
      trailing: const WebTag(
        label: '2 PENDING',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WebRowTile(
            icon: Icons.table_chart_rounded,
            title: 'Case log · CSV',
            subtitle: 'Last sample export 2 days ago',
            dense: true,
          ),
          const SizedBox(height: 8),
          const WebRowTile(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Monthly brief · PDF',
            subtitle: 'Waiting for a second approver',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            dense: true,
          ),
          const SizedBox(height: 10),
          const WebMeter(
            label: 'Export health',
            value: .86,
            caption: 'Most sample exports finish under a minute',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Request export',
              icon: Icons.file_download_rounded,
              primary: true,
              onPressed: () => ecSnack(context, 'Sample export requested.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncPanel extends StatelessWidget {
  const _SyncPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Recent sync',
      meta: 'Sample connector activity',
      trailing: const WebTag(label: 'LIVE SAMPLE', color: EcColors.emerald700),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.sms_rounded,
            title: 'SMS gateway',
            subtitle: '182 sample messages delivered · 12s ago',
            dense: true,
            trailing: WebTag(label: 'OK', color: EcColors.emerald700),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.emergency_rounded,
            title: '911 CAD relay',
            subtitle: 'No sample handoffs waiting · 40s ago',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            dense: true,
            trailing: WebTag(
              label: 'OK',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.cloud_rounded,
            title: 'Weather feed',
            subtitle: 'Last sample packet 18 minutes old',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            dense: true,
            trailing: WebTag(
              label: 'RETRY',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.map_rounded,
            title: 'City GIS',
            subtitle: '31 sample shelters re-indexed · 3m ago',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
            trailing: WebTag(
              label: 'OK',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
          ),
        ],
      ),
    );
  }
}
