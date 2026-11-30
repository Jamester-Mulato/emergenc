import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart'
    show ecSnack, showCall911Dialog, EcButton, EcButtonStyle, EcCard;
import 'emergency_content.dart';
import 'emergency_media.dart';

class EmergencyGuidanceScreen extends StatelessWidget {
  const EmergencyGuidanceScreen({super.key, required this.guidance});

  final EmergencyGuidance guidance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    children: [
                      Row(
                        children: [
                          EcIconCircleButton(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              guidance.title,
                              style: EcTheme.h3.copyWith(fontSize: 16),
                            ),
                          ),
                          EcPill(
                            label: guidance.isApproved
                                ? 'REVIEWED'
                                : 'PENDING REVIEW',
                            color: guidance.isApproved
                                ? EcColors.emerald700
                                : EcColors.amber800,
                            soft: guidance.isApproved
                                ? EcColors.mint
                                : EcColors.amberSoft,
                            fontSize: 9.5,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        guidance.intro,
                        style: EcTheme.body.copyWith(height: 1.5),
                      ),
                      if (!guidance.isApproved) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: EcColors.amberSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: EcColors.amberLine),
                          ),
                          child: Text(
                            'Draft guidance pending clinical review. Call 911 '
                            'first. This does not replace first-aid training.',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10,
                              height: 1.45,
                              color: EcColors.amber800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _section(
                        'A. Recognize the emergency',
                        guidance.recognize.map(_bullet).toList(),
                      ),
                      _section(
                        'B. What to do',
                        [
                          for (var index = 0; index < guidance.doSteps.length; index++)
                            _numbered(index + 1, guidance.doSteps[index]),
                        ],
                      ),
                      _section(
                        'C. What NOT to do',
                        guidance.doNot
                            .map(
                              (item) => _bullet(
                                item,
                                color: EcColors.sos,
                                icon: Icons.close_rounded,
                              ),
                            )
                            .toList(),
                      ),
                      _section(
                        'D. What to tell emergency responders',
                        guidance.tellResponders.map(_bullet).toList(),
                      ),
                      _section(
                        'E. Visual demonstration',
                        [
                          EmergencyVisual(
                            icon: guidance.icon,
                            color: guidance.color,
                            soft: guidance.soft,
                            caption: guidance.visualHint,
                          ),
                          if (guidance.isCpr) ...[
                            const SizedBox(height: 10),
                            _cprAges(),
                          ],
                        ],
                      ),
                      _section(
                        'F. Emergency call shortcut',
                        [
                          EcButton(
                            label: 'Call 911',
                            icon: Icons.phone_in_talk_rounded,
                            style: EcButtonStyle.danger,
                            onPressed: () => showCall911Dialog(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _sources(context),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: EcButton(
                    label: 'Call 911 now',
                    icon: Icons.phone_in_talk_rounded,
                    style: EcButtonStyle.danger,
                    height: 50,
                    onPressed: () => showCall911Dialog(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: EcCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: EcTheme.h3.copyWith(fontSize: 13)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _bullet(
    String text, {
    Color color = EcColors.ink2,
    IconData icon = Icons.circle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Icon(icon, size: 6.5, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: EcTheme.body.copyWith(fontSize: 11.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numbered(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: EcColors.emerald700,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: EcTheme.body.copyWith(fontSize: 11.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cprAges() {
    return Row(
      children: [
        Expanded(child: _ageCard('Adult', '5–6 cm', '100–120/min')),
        const SizedBox(width: 7),
        Expanded(child: _ageCard('Child', '1/3 chest', '100–120/min')),
        const SizedBox(width: 7),
        Expanded(child: _ageCard('Infant', '4 cm', '100–120/min')),
      ],
    );
  }

  Widget _ageCard(String age, String depth, String rate) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            age,
            style: EcTheme.smallStrong.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text('Depth $depth', style: EcTheme.tiny.copyWith(fontSize: 9)),
          Text('Rate $rate', style: EcTheme.tiny.copyWith(fontSize: 9)),
        ],
      ),
    );
  }

  Widget _sources(BuildContext context) {
    return EcCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SOURCES AND REVIEW',
            style: EcTheme.eyebrow.copyWith(fontSize: 8.5),
          ),
          const SizedBox(height: 4),
          for (final source in guidance.sources)
            InkWell(
              onTap: () => _openSource(context, source.url),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.open_in_new_rounded,
                      size: 13,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${source.organization} — ${source.title}',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Text(
            'Version ${guidance.version} · '
            '${guidance.isApproved ? 'Reviewed ${_date(guidance.reviewDate)}' : 'Pending clinical review'}',
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Future<void> _openSource(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ecSnack(context, 'Could not open the official source.');
    }
  }

  String _date(DateTime? value) {
    if (value == null) return 'not recorded';
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
