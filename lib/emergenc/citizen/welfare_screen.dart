import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack;
import 'tracking_screen.dart';
import 'welfare/welfare_models.dart';
import 'welfare/welfare_sheets.dart';
import 'welfare/welfare_widgets.dart';

class WelfareScreen extends StatelessWidget {
  const WelfareScreen({super.key});

  void _quickExit(BuildContext context) {
    final state = EcScope.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    state.setCitizenTab(0);
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Quick exit — no draft was kept.'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.viewPaddingOf(context).bottom + 104,
          ),
        ),
      );
  }

  Future<void> _choose(BuildContext context, WelfarePath path) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: path.soft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(path.icon, color: path.color),
        ),
        title: Text(
          path.twoDesks
              ? 'This goes to two desks immediately.'
              : 'This goes to a restricted desk.',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              path.twoDesks
                  ? 'This report will be routed to CSWDO Cabadbaran and the PNP Women & Children Desk. Continue?'
                  : 'This report will be routed to CSWDO Cabadbaran. Continue?',
            ),
            const SizedBox(height: 9),
            const EcNotice(
              message:
                  'Restricted access. Only authorized CSWDO and PNP WCPD staff can view the details. '
                  'Your name is not required.',
              icon: Icons.lock_outline_rounded,
              color: EcColors.welfare,
              soft: EcColors.welfareSoft,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EcColors.welfare,
              minimumSize: const Size(150, 46),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue discreetly'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WelfareReportScreen(
          reason: path.reason,
          subtitle: path.subtitle,
          twoDesks: path.twoDesks,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EcPageScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          30,
        ),
        children: [
          EcTopBar(
            eyebrow: 'Restricted · private',
            title: 'Private help',
            subtitle: 'Discreet, restricted help',
            showBack: true,
            actions: [
              EcPressable(
                onTap: () => _quickExit(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.sosSoft,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: EcColors.sosLine),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 12,
                        color: EcColors.sosDeep,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'Exit',
                        style: EcTheme.label.copyWith(
                          fontSize: 10.5,
                          color: EcColors.sosDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          EcReveal(child: WelfareHero(onExit: () => _quickExit(context))),
          const SizedBox(height: 10),
          EcNotice(
            title: 'Immediate danger?',
            message: 'Call 911 first. This form is for support and follow-up, not for an active rescue.',
            icon: Icons.call_rounded,
            color: EcColors.sosDeep,
            soft: EcColors.sosSoft,
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'Choose a path',
            title: 'What kind of help?',
            subtitle:
                'Pick the closest fit. You can explain in your own words.',
          ),
          for (var i = 0; i < WelfareSample.paths.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == WelfareSample.paths.length - 1 ? 0 : 7,
              ),
              child: WelfarePathCard(
                path: WelfareSample.paths[i],
                onTap: () => _choose(context, WelfareSample.paths[i]),
              ),
            ),
          const SizedBox(height: 16),
          WelfareSectionTitle(
            eyebrow: 'How it works',
            title: 'What happens after send',
          ),
          WelfarePanel(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              children: [
                for (var i = 0; i < WelfareSample.steps.length; i++)
                  WelfareStepRow(
                    step: WelfareSample.steps[i],
                    last: i == WelfareSample.steps.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          EcPressable(
            onTap: () => showWelfareQuickExitSheet(context),
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: EcColors.welfareSoft,
                borderRadius: BorderRadius.circular(EcRadius.md),
                border: Border.all(
                  color: EcColors.welfare.withValues(alpha: .14),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.visibility_off_rounded,
                    size: 15,
                    color: EcColors.welfare,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'If someone can see your phone, use Quick exit at the top. '
                      'It leaves this screen without keeping a draft.',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        height: 1.5,
                        color: EcColors.welfare.withValues(alpha: .95),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const WelfareFooter(),
        ],
      ),
    );
  }
}

class WelfareReportScreen extends StatefulWidget {
  const WelfareReportScreen({
    super.key,
    required this.reason,
    this.subtitle = '',
    this.twoDesks = true,
  });

  final String reason;
  final String subtitle;
  final bool twoDesks;

  @override
  State<WelfareReportScreen> createState() => _WelfareReportScreenState();
}

class _WelfareReportScreenState extends State<WelfareReportScreen> {
  final TextEditingController _details = TextEditingController();
  final TextEditingController _safePlace = TextEditingController();
  bool _forMe = true;
  bool _canCall = false;
  bool _shareLocation = false;
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    _safePlace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EcPageScaffold(
      bottomBar: WelfareSendBar(
        sending: _sending,
        onSend: () => showWelfareSendSheet(context, onSend: _send),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          132,
        ),
        children: [
          EcTopBar(
            eyebrow: 'Restricted case',
            title: widget.reason,
            subtitle: widget.subtitle,
            showBack: true,
            actions: [
              EcPressable(
                onTap: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  EcScope.of(context).setCitizenTab(0);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.sosSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Exit',
                    style: EcTheme.label.copyWith(
                      fontSize: 10.5,
                      color: EcColors.sosDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          EcNotice(
            message:
                'This form is private. The public feed never shows welfare reports. '
                'Your name is not required.',
            icon: Icons.lock_outline_rounded,
            color: EcColors.welfare,
            soft: EcColors.welfareSoft,
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.visibility_off_rounded,
                size: 11,
                color: EcColors.welfare,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  'Anonymous route · no public alert · restricted desks only',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ),
              EcPressable(
                onTap: () => showWelfareQuickExitSheet(context),
                child: Text(
                  'Quick exit',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.sosDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'Who needs help',
            title: 'Is this for you?',
            bottom: 7,
          ),
          Row(
            children: [
              Expanded(
                child: EcChoiceChip(
                  label: 'For me',
                  selected: _forMe,
                  onTap: () => setState(() => _forMe = true),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: EcChoiceChip(
                  label: 'For someone else',
                  selected: !_forMe,
                  onTap: () => setState(() => _forMe = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'What is happening',
            title: 'Tell us in your words',
            subtitle: 'Only what you are comfortable sharing.',
            bottom: 7,
          ),
          TextField(
            controller: _details,
            minLines: 4,
            maxLines: 7,
            decoration: const InputDecoration(
              hintText: 'Example: A neighbor keeps threatening a child. I am worried about their safety.',
            ),
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'Safety',
            title: 'Where can someone meet you?',
            subtitle:
                'A landmark or safe public place. Never an unsafe address.',
            bottom: 7,
          ),
          TextField(
            controller: _safePlace,
            decoration: const InputDecoration(
              hintText: 'Example: Barangay hall, or a trusted neighbor’s house',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'Contact',
            title: 'How should they reach you?',
            bottom: 7,
          ),
          EcPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            child: Column(
              children: [
                EcSettingRow(
                  icon: Icons.call_outlined,
                  title: 'A caseworker may call',
                  subtitle: 'Only the restricted desk sees your number',
                  trailing: Switch(
                    value: _canCall,
                    onChanged: (v) => setState(() => _canCall = v),
                  ),
                ),
                const EcSoftDivider(),
                EcSettingRow(
                  icon: Icons.my_location_rounded,
                  title: 'Share a safe location',
                  subtitle: 'Only while this case is open',
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                  trailing: Switch(
                    value: _shareLocation,
                    onChanged: (v) => setState(() => _shareLocation = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          WelfareSectionTitle(
            eyebrow: 'Routing',
            title: 'Where this will go',
            bottom: 7,
          ),
          WelfarePanel(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              children: [
                WelfareOfficeRow(
                  name: 'CSWDO Cabadbaran',
                  role: 'Caseworker · primary',
                  color: EcColors.welfare,
                  soft: EcColors.welfareSoft,
                  last: !widget.twoDesks,
                ),
                if (widget.twoDesks)
                  const WelfareOfficeRow(
                    name: 'PNP Women & Children Desk',
                    role: 'Safety · restricted',
                    color: EcColors.sos,
                    soft: EcColors.sosSoft,
                    last: true,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          EcNotice(
            message: 'If there is immediate danger, call 911. Do not wait for a caseworker to reply in the app.',
            icon: Icons.warning_amber_rounded,
            color: EcColors.sosDeep,
            soft: EcColors.sosSoft,
          ),
          const SizedBox(height: 12),
          const WelfareFooter(),
        ],
      ),
    );
  }

  Future<void> _send() async {
    if (_details.text.trim().isEmpty) {
      ecSnack(context, 'Add a short note so the desk can triage it.');
      return;
    }
    setState(() => _sending = true);
    EcHaptics.success();
    final report = EcReport(
      id: 'EMC-W${DateTime.now().millisecondsSinceEpoch % 10000}',
      cluster: EcCluster.welfare,
      type: widget.reason,
      barangay: _safePlace.text.trim().isEmpty
          ? 'Location withheld'
          : _safePlace.text.trim(),
      landmark: _forMe ? 'for myself' : 'for someone else',
      severity: EcSeverity.major,
      status: EcReportStatus.sent,
      sentAt: DateTime.now(),
      channel: EcChannel.app,
      note: _details.text.trim(),
      helperNeeded: const ['Welfare support'],
      anonymous: true,
      offices: widget.twoDesks
          ? const ['CSWDO Cabadbaran', 'PNP Women & Children Desk']
          : const ['CSWDO Cabadbaran'],
      primaryOffice: 'CSWDO Cabadbaran',
      backupOffice: widget.twoDesks ? 'PNP Women & Children Desk' : null,
      updates: const [],
    );
    EcScope.of(context).sendReport(report);
    if (!mounted) return;
    setState(() => _sending = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => TrackingScreen(report: report)),
    );
  }
}
