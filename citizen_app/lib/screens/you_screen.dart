import 'package:flutter/material.dart';

import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';

class YouScreen extends StatelessWidget {
  const YouScreen({
    super.key,
    required this.savedCount,
    required this.onOpenSaved,
    required this.onOpenAlerts,
  });

  final int savedCount;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenAlerts;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 126),
      child: EcReveal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: EcColors.forest,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x140A6B3D),
                        blurRadius: 0,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'JD',
                    style: EcTheme.display.copyWith(
                      fontSize: 15,
                      color: EcColors.lime,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Juan Dela Cruz', style: EcTheme.h3.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        'Cabadbaran City · saved on this device',
                        style: EcTheme.small.copyWith(fontSize: 8.5),
                      ),
                      const SizedBox(height: 5),
                      const Wrap(
                        spacing: 4,
                        children: [
                          EcPill(label: 'Offline ready', tone: EcTone.green, icon: Icons.cloud_done_rounded),
                          EcPill(label: 'No account needed', tone: EcTone.gray, icon: Icons.lock_outline_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Stat(value: '$savedCount', label: 'Saved')),
                const SizedBox(width: 6),
                const Expanded(child: _Stat(value: '3', label: 'Alerts')),
                const SizedBox(width: 6),
                const Expanded(child: _Stat(value: '1.2k', label: 'Records')),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: EcColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: EcColors.line),
                boxShadow: EcShadows.soft,
              ),
              child: Column(
                children: [
                  _MenuRow(
                    icon: Icons.bookmark_rounded,
                    title: 'Saved',
                    trailing: '$savedCount items',
                    onTap: onOpenSaved,
                  ),
                  _MenuRow(
                    icon: Icons.notifications_rounded,
                    title: 'Alerts',
                    trailing: '3 updates',
                    onTap: onOpenAlerts,
                  ),
                  _MenuRow(
                    icon: Icons.cloud_download_rounded,
                    title: 'Offline & privacy',
                    trailing: 'On',
                    onTap: () {},
                  ),
                  _MenuRow(
                    icon: Icons.palette_rounded,
                    title: 'Appearance',
                    trailing: 'System',
                    onTap: () {},
                  ),
                  _MenuRow(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & about',
                    trailing: 'v1.0',
                    onTap: () {},
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EcColors.amberSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 14, color: EcColors.amber),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Profile and saved items live on this device. There is no '
                      'citizen account, and no location is shared without asking.',
                      style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: EcTheme.title.copyWith(fontSize: 15)),
          const SizedBox(height: 1),
          Text(label, style: EcTheme.small.copyWith(fontSize: 7.5)),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: EcColors.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: EcColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 15, color: EcColors.ink2),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 10)),
            ),
            Text(trailing, style: EcTheme.small.copyWith(fontSize: 8)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFFA7B7AD)),
          ],
        ),
      ),
    );
  }
}

