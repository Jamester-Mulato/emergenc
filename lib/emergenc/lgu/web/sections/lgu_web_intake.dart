import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../lgu_web_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import 'section_kit.dart';

class LguWebIntakeScreen extends StatefulWidget {
  const LguWebIntakeScreen({super.key});

  @override
  State<LguWebIntakeScreen> createState() => _LguWebIntakeScreenState();
}

class _LguWebIntakeScreenState extends State<LguWebIntakeScreen> {
  String _cluster = 'Fire';
  String _severity = 'High';
  bool _anonymous = true;
  bool _consent = true;
  bool _recording = true;
  final Set<String> _channels = {'Call', 'SMS'};

  static const _clusters = ['Fire', 'Medical', 'Disaster', 'Road', 'Peace'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      children: [
        WebPageHero(
          eyebrow: 'Operator intake',
          title: 'The call comes\nin first.',
          subtitle:
              'A guided intake that turns a frightened caller into a clean, '
              'routed case. Sample line, sample caller, sample routing.',
          chips: [
            const LguWebChip(
              label: 'LIVE CALL',
              color: Colors.white,
              soft: EcColors.sos,
              fontSize: 8,
            ),
            const LguWebChip(
              label: 'SAMPLE LINE',
              color: EcColors.emerald900,
              soft: Colors.white,
              fontSize: 7.5,
            ),
            WebDot(color: EcColors.lime, size: 8),
          ],
          actions: [
            WebHeroAction(
              label: 'New intake',
              icon: Icons.add_call,
              lime: true,
              onTap: () => ecSnack(context, 'New sample intake started.'),
            ),
            WebHeroAction(
              label: 'Call script',
              icon: Icons.menu_book_rounded,
              onTap: () => _script(context),
            ),
            WebHeroAction(
              label: '911 guidance',
              icon: Icons.emergency_share_rounded,
              danger: true,
              onTap: () => _emergency(context),
            ),
          ],
          metric: '02:14',
          metricLabel: 'call timer',
          metricCaption: 'Sample caller · line quality good',
        ),
        const SizedBox(height: 12),
        const WebMetricRow(
          metrics: [
            WebMetric(
              label: 'Intakes today',
              value: '37',
              icon: Icons.call_received_rounded,
              caption: '18 calls · 12 SMS · 7 walk-in',
              spark: [12, 16, 14, 22, 28, 31, 37],
            ),
            WebMetric(
              label: 'Median intake',
              value: '3m 40s',
              icon: Icons.timer_outlined,
              caption: 'Sample target is under 5 minutes',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
              delta: '-24s',
            ),
            WebMetric(
              label: 'Routed first time',
              value: '94%',
              icon: Icons.alt_route_rounded,
              caption: '2 cases needed a manual reroute',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
            WebMetric(
              label: 'Duplicates caught',
              value: '5',
              icon: Icons.copy_all_rounded,
              caption: 'Linked before a new case was made',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
            WebMetric(
              label: 'Caller safety flags',
              value: '1',
              icon: Icons.shield_rounded,
              caption: 'Restricted handling · welfare desk',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1180;
            final caller = const _CallerPanel();
            final form = _IntakeForm(
              cluster: _cluster,
              severity: _severity,
              anonymous: _anonymous,
              consent: _consent,
              recording: _recording,
              channels: _channels,
              onCluster: (value) => setState(() => _cluster = value),
              onSeverity: (value) => setState(() => _severity = value),
              onAnonymous: (value) => setState(() => _anonymous = value),
              onConsent: (value) => setState(() => _consent = value),
              onRecording: (value) => setState(() => _recording = value),
              onChannel: (value) => setState(() {
                _channels.contains(value)
                    ? _channels.remove(value)
                    : _channels.add(value);
              }),
              onSave: () => _save(context),
            );
            final route = _RoutingPreview(
              cluster: _cluster,
              severity: _severity,
              anonymous: _anonymous,
            );
            if (narrow) {
              return Column(
                children: [
                  caller,
                  const SizedBox(height: 10),
                  form,
                  const SizedBox(height: 10),
                  route,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: caller),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: form),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: route),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            final duplicates = const _DuplicateCheck();
            const recent = _RecentIntakes();
            const prompts = _PromptPanel();
            if (narrow) {
              return Column(
                children: [
                  duplicates,
                  const SizedBox(height: 10),
                  recent,
                  const SizedBox(height: 10),
                  prompts,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: duplicates),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: recent),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: prompts),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        const WebNote(
          text:
              'Sample intake only. The caller, phone number and location are '
              'invented. Nothing is dispatched and no record leaves this demo.',
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.mint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.alt_route_rounded,
            color: EcColors.emerald700,
          ),
        ),
        title: const Text('Create sample report?'),
        content: Text(
          'A $_severity $_cluster case would be created and routed to the named '
          'primary desk. This is demo data, not a real dispatch.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Create report'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      ecSnack(context, 'Sample $_cluster case created.');
    }
  }

  Future<void> _script(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: BoxDecoration(
          color: EcColors.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: EcShadows.floating,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const EcLottie('flow', size: 46),
                  const SizedBox(width: 8),
                  Text(
                    'Sample call script',
                    style: EcTheme.h3.copyWith(fontSize: 17),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final line in const [
                '“Is anyone hurt right now?”',
                '“Where exactly are you? A landmark is fine.”',
                '“Are you somewhere safe while we talk?”',
                '“Is this the first time you have reported this?”',
                '“Would you like to stay anonymous?”',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.subdirectory_arrow_right_rounded,
                        size: 14,
                        color: EcColors.emerald600,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          line,
                          style: EcTheme.small.copyWith(
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: LguWebAction(
                  label: 'Close',
                  primary: true,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _emergency(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.sosSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.emergency_rounded, color: EcColors.sos),
        ),
        title: const Text('911 stays first'),
        content: const Text(
          'If a caller is in immediate danger, the operator ends this intake and '
          'transfers to 911. The sample intake resumes only after the emergency '
          'line takes over.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }
}

class _CallerPanel extends StatelessWidget {
  const _CallerPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Caller',
      meta: 'Sample · anonymized',
      trailing: const WebTag(
        label: 'LIVE',
        color: EcColors.sos,
        soft: EcColors.sosSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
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
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anonymous caller',
                        style: EcTheme.smallStrong.copyWith(
                          fontSize: 10.5,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '+63 9•• ••• 4417 · sample',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 8.5,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          const WebRowTile(
            icon: Icons.place_rounded,
            title: 'Poblacion 2, near the market',
            subtitle: 'Approximate · 40 m accuracy',
            dense: true,
          ),
          const SizedBox(height: 7),
          const WebRowTile(
            icon: Icons.language_rounded,
            title: 'Cebuano → English',
            subtitle: 'Interpreter joined at 00:38',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
          ),
          const SizedBox(height: 7),
          const WebRowTile(
            icon: Icons.wifi_calling_3_rounded,
            title: 'Line quality good',
            subtitle: 'Sample carrier · no drops',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
          ),
          const SizedBox(height: 9),
          const WebNote(
            icon: Icons.hearing_disabled_rounded,
            text:
                'Caller asked to stay anonymous. Do not read the number back.',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
        ],
      ),
    );
  }
}

class _IntakeForm extends StatelessWidget {
  const _IntakeForm({
    required this.cluster,
    required this.severity,
    required this.anonymous,
    required this.consent,
    required this.recording,
    required this.channels,
    required this.onCluster,
    required this.onSeverity,
    required this.onAnonymous,
    required this.onConsent,
    required this.onRecording,
    required this.onChannel,
    required this.onSave,
  });

  final String cluster;
  final String severity;
  final bool anonymous;
  final bool consent;
  final bool recording;
  final Set<String> channels;
  final ValueChanged<String> onCluster;
  final ValueChanged<String> onSeverity;
  final ValueChanged<bool> onAnonymous;
  final ValueChanged<bool> onConsent;
  final ValueChanged<bool> onRecording;
  final ValueChanged<String> onChannel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Intake form',
      meta: 'What the operator captures',
      trailing: const WebTag(
        label: 'STEP 2 OF 3',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(text: 'Cluster'),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final item in _LguWebIntakeScreenState._clusters)
                _ChoiceChip(
                  label: item,
                  selected: cluster == item,
                  onTap: () => onCluster(item),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _FieldLabel(text: 'Severity'),
          const SizedBox(height: 5),
          Row(
            children: [
              for (final item in const ['Low', 'Medium', 'High', 'Critical'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: _ChoiceChip(
                      label: item,
                      selected: severity == item,
                      onTap: () => onSeverity(item),
                      full: true,
                      color: item == 'Critical' ? EcColors.sos : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _FieldLabel(text: 'What is happening'),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.border),
            ),
            child: Text(
              '“Smoke coming from the second floor of the building beside the '
              'market. People are outside. No one is hurt that I can see.”',
              style: EcTheme.small.copyWith(fontSize: 9.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 9),
          _FieldLabel(text: 'How the report arrived'),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final item in const ['Call', 'SMS', 'Walk-in', 'Radio'])
                _ChoiceChip(
                  label: item,
                  selected: channels.contains(item),
                  onTap: () => onChannel(item),
                ),
            ],
          ),
          const SizedBox(height: 9),
          _ToggleRow(
            title: 'Keep the caller anonymous',
            subtitle: 'Name and number stay masked on the case file.',
            value: anonymous,
            onChanged: onAnonymous,
          ),
          _ToggleRow(
            title: 'Consent to share details with responders',
            subtitle:
                'Required for routing · welfare cases use restricted consent.',
            value: consent,
            onChanged: onConsent,
          ),
          _ToggleRow(
            title: 'Sample call recording',
            subtitle: 'Demo only. Nothing is stored on this device.',
            value: recording,
            onChanged: onRecording,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: LguWebAction(
                  label: 'Create sample report',
                  icon: Icons.alt_route_rounded,
                  primary: true,
                  onPressed: onSave,
                ),
              ),
              const SizedBox(width: 7),
              LguWebAction(
                label: 'Hold',
                icon: Icons.pause_rounded,
                onPressed: () => ecSnack(context, 'Sample intake held.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.full = false,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool full;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? EcColors.emerald700;
    final chip = AnimatedContainer(
      duration: EcMotion.fast,
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? accent : Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: selected ? accent : EcColors.border),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: EcTheme.tiny.copyWith(
          fontSize: 8.5,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? Colors.white : EcColors.inkSoft,
        ),
      ),
    );
    return EcPressable(
      onTap: onTap,
      child: full ? SizedBox(width: double.infinity, child: chip) : chip,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: EcTheme.eyebrow.copyWith(fontSize: 7.5),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 9.5)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
              ],
            ),
          ),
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

class _RoutingPreview extends StatelessWidget {
  const _RoutingPreview({
    required this.cluster,
    required this.severity,
    required this.anonymous,
  });

  final String cluster;
  final String severity;
  final bool anonymous;

  static const _routes = {
    'Fire': ('BFP Cabadbaran', 'CDRRMO Cabadbaran', '4 min'),
    'Medical': ('City Health Office', 'RHU Cabadbaran', '5 min'),
    'Disaster': ('CDRRMO Cabadbaran', 'Barangay DRRM', '3 min'),
    'Road': ('City Engineering', 'Traffic Management', '10 min'),
    'Peace': ('PNP Cabadbaran', 'Barangay Peacekeeping', '5 min'),
  };

  @override
  Widget build(BuildContext context) {
    final route = _routes[cluster]!;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF042416), Color(0xFF073A24), Color(0xFF0E6B40)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.alt_route_rounded,
                size: 15,
                color: EcColors.lime,
              ),
              const SizedBox(width: 5),
              Text(
                'ROUTING PREVIEW',
                style: EcTheme.eyebrow.copyWith(
                  fontSize: 8,
                  color: EcColors.lime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            '$severity $cluster case',
            style: EcTheme.h3.copyWith(fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            anonymous ? 'Anonymous reporter' : 'Named reporter',
            style: EcTheme.tiny.copyWith(
              fontSize: 8.5,
              color: EcColors.heroMuted,
            ),
          ),
          const SizedBox(height: 10),
          const WebFlowStrip(
            steps: ['Intake', 'Triage', 'Primary', 'Backup'],
            active: 2,
            color: EcColors.lime,
          ),
          const SizedBox(height: 10),
          _RouteLine(label: 'Primary desk', value: route.$1),
          _RouteLine(label: 'Backup desk', value: route.$2),
          _RouteLine(label: 'Ack window', value: route.$3),
          _RouteLine(
            label: 'Escalation',
            value: 'Automatic to backup after window',
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 13,
                  color: EcColors.lime,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Sample rule. Real windows are set by the LGU.',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 8,
                      color: EcColors.heroMuted,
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
}

class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 7.5,
                color: EcColors.heroMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: EcTheme.tiny.copyWith(
                fontSize: 8.5,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DuplicateCheck extends StatelessWidget {
  const _DuplicateCheck();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Possible duplicates',
      meta: 'Same cluster or landmark · last 2 hours',
      trailing: const WebTag(
        label: '2 MATCHES',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        children: [
          _DuplicateRow(
            title: 'Smoke reported · Poblacion 2',
            detail: 'SMS · 6 minutes ago · 91% similar',
            action: 'Link',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
          const SizedBox(height: 8),
          _DuplicateRow(
            title: 'Burning smell near market',
            detail: 'Call · 14 minutes ago · 78% similar',
            action: 'Review',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
          const SizedBox(height: 9),
          const WebNote(
            icon: Icons.merge_rounded,
            text:
                'Linking keeps one case file and attaches both reports as evidence. '
                'Merging is sample-only in this preview.',
          ),
        ],
      ),
    );
  }
}

class _DuplicateRow extends StatelessWidget {
  const _DuplicateRow({
    required this.title,
    required this.detail,
    required this.action,
    required this.color,
    required this.soft,
  });

  final String title;
  final String detail;
  final String action;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.copy_all_rounded, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                ),
                Text(detail, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
              ],
            ),
          ),
          WebTag(label: action.toUpperCase(), color: color, soft: soft),
        ],
      ),
    );
  }
}

class _RecentIntakes extends StatelessWidget {
  const _RecentIntakes();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Recent intakes',
      meta: 'Sample shift queue',
      trailing: const Icon(
        Icons.receipt_long_rounded,
        size: 15,
        color: EcColors.emerald700,
      ),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.local_fire_department_rounded,
            title: 'Smoke · Poblacion 2',
            subtitle: '02:14 call · routed to BFP',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            dense: true,
            trailing: WebTag(
              label: 'NEW',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.medical_services_rounded,
            title: 'Chest pain · Sanghan',
            subtitle: '03:02 call · ambulance sent',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
            trailing: WebTag(
              label: 'ROUTED',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.water_damage_rounded,
            title: 'Rising water · Bay-ang',
            subtitle: 'SMS · linked to 3 reports',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
            trailing: WebTag(
              label: 'LINKED',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.shield_rounded,
            title: 'Welfare case · restricted',
            subtitle: 'Walk-in · CSWDO only',
            color: EcColors.emerald700,
            dense: true,
            trailing: WebTag(label: 'RESTRICTED', color: EcColors.emerald700),
          ),
        ],
      ),
    );
  }
}

class _PromptPanel extends StatelessWidget {
  const _PromptPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Operator prompts',
      meta: 'Quiet guidance, not a script wall',
      trailing: const WebTag(
        label: '3 TIPS',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WebNote(
            icon: Icons.mic_rounded,
            text: 'Let the caller finish the first sentence before typing.',
          ),
          const SizedBox(height: 7),
          const WebNote(
            icon: Icons.place_rounded,
            text: 'Ask for a landmark, not an exact address, if the caller is moving.',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
          const SizedBox(height: 7),
          const WebNote(
            icon: Icons.volunteer_activism_rounded,
            text: 'Welfare and protection cases go to CSWDO. Do not read details aloud.',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Open full playbook',
              icon: Icons.menu_book_rounded,
              onPressed: () => ecSnack(context, 'Sample playbook opened.'),
            ),
          ),
        ],
      ),
    );
  }
}
