import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class YouScreen extends StatefulWidget {
  const YouScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenSaved,
    required this.onOpenSos,
  });

  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenSos;

  @override
  State<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends State<YouScreen> {
  bool _synced = true;
  bool _toast = false;

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'You',
      subtitle: 'City of Pasig — Verified Care Portal',
      navIndex: 3,
      onNav: widget.onNavigateTab,
      onSos: widget.onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          _privacyBanner(),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('Saved & Offline', style: EcType.headlineMd.copyWith(fontSize: 22)),
              const Spacer(),
              const EcPill(label: 'Guest Mode', tone: EcTone.green, dot: true),
            ],
          ),
          const SizedBox(height: 12),
          _deviceIdentity(),
          const SizedBox(height: 10),
          _offlinePack(),
          if (_toast) ...[
            const SizedBox(height: 10),
            _toastCard(),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'SAVED LOCALLY & EMERGENCY HUB',
                style: EcType.labelSm.copyWith(fontSize: 9, letterSpacing: 0.7, color: EcColors.onSurfaceVariant),
              ),
              const Spacer(),
              Text('4 Active Cards', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.secondary)),
            ],
          ),
          const SizedBox(height: 8),
          _hubItem(
            icon: Symbols.bookmark_heart,
            tone: EcTone.green,
            title: 'Saved Care Facilities',
            count: '3',
            detail: 'Pasig Gen, Rizal Med, San Nicolas Clinic',
            onTap: widget.onOpenSaved,
          ),
          const SizedBox(height: 8),
          _hubItem(
            icon: Symbols.volunteer_activism,
            tone: EcTone.lime,
            title: 'Saved Assistance Programmes',
            count: '2',
            detail: 'AICS Medical Subsidy & Libreng Gamot',
            onTap: widget.onOpenSaved,
          ),
          const SizedBox(height: 8),
          _alertsRow(),
          const SizedBox(height: 8),
          _iceCard(),
          const SizedBox(height: 14),
          _accessibilityCard(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Symbols.account_balance, size: 15, color: EcColors.muted, fill: 1),
              const SizedBox(width: 5),
              Text('Pasig City Health Dept', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              const SizedBox(width: 5),
              const EcPill(label: 'v2.4.0', tone: EcTone.gray),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _privacyBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          const EcDot(size: 8),
          const SizedBox(width: 6),
          Text('Pasig Civic Grid #7', style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.onSurface)),
          const Spacer(),
          _miniTag(Symbols.smartphone, 'Device-Only', EcColors.secondary),
          const SizedBox(width: 4),
          _miniTag(Symbols.lock, 'Encrypted', EcColors.primary),
          const SizedBox(width: 4),
          _miniTag(Symbols.cloud_off, 'Zero Cloud', EcColors.onSurfaceVariant),
        ],
      ),
    );
  }

  Widget _miniTag(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: EcColors.surfaceLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(label, style: EcType.labelSm.copyWith(fontSize: 8, color: color)),
          ],
        ),
      );

  Widget _deviceIdentity() {
    return EcCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: EcColors.surfaceLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Symbols.shield_person, size: 24, color: EcColors.primary, fill: 1),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Citizen Profile', style: EcType.headlineSm.copyWith(fontSize: 16)),
                Text(
                  'Local Device Vault • 0 B Cloud',
                  style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const EcPill(label: 'Ready', tone: EcTone.green, icon: Symbols.verified),
        ],
      ),
    );
  }

  Widget _offlinePack() {
    return EcCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: EcColors.tertiaryFixed.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Symbols.offline_pin, size: 20, color: EcColors.tertiary, fill: 1),
              ),
              const SizedBox(width: 8),
              Text('Offline Pack', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: EcColors.secondary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '100% READY',
                  style: EcType.labelSm.copyWith(fontSize: 8, color: Colors.white, letterSpacing: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: EcColors.surfaceLow.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('4.8 MB Cached', style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurface, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text('Mesh #04', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.secondary)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          height: 9,
                          color: EcColors.surfaceHigh,
                          child: FractionallySizedBox(
                            widthFactor: _synced ? 1 : 0.45,
                            alignment: Alignment.centerLeft,
                            child: ColoredBox(color: EcColors.secondary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _synced ? 'Today 08:30 AM • LGU Direct' : 'Syncing directory…',
                        style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => setState(() {
                    _synced = !_synced;
                    _toast = true;
                  }),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: EcColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Symbols.sync, size: 17, color: Colors.white, fill: 1),
                        const SizedBox(width: 4),
                        Text('Sync', style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(child: _OfflineStat(Symbols.local_hospital, '14', 'Clinics')),
              SizedBox(width: 6),
              Expanded(child: _OfflineStat(Symbols.medical_services, '8', 'Programs')),
              SizedBox(width: 6),
              Expanded(child: _OfflineStat(Symbols.map, 'Mesh', 'Map Grid')),
              SizedBox(width: 6),
              Expanded(child: _OfflineStat(Symbols.cardiology, 'Audio', 'First Aid')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toastCard() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EcColors.surfaceHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          const Icon(Symbols.check_circle, size: 18, color: EcColors.secondary, fill: 1),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'Directory synchronised with Pasig LGU.',
              style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurface),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _toast = false),
            child: const Icon(Symbols.close, size: 16, color: EcColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _hubItem({
    required IconData icon,
    required EcTone tone,
    required String title,
    required String count,
    required String detail,
    required VoidCallback onTap,
  }) {
    final colors = EcData.tone(tone);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: EcColors.surfaceLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: EcShadow.card,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 22, color: colors.fg, fill: 1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcType.headlineSm.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: EcColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(count, style: EcType.labelSm.copyWith(fontSize: 9)),
                      ),
                    ],
                  ),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Icon(Symbols.chevron_right, size: 18, color: EcColors.outline),
          ],
        ),
      ),
    );
  }

  Widget _alertsRow() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: EcColors.surfaceLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Symbols.notification_important, size: 22, color: EcColors.secondary, fill: 1),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Verified LGU Updates & Alerts',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcType.headlineSm.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const EcDot(size: 6),
                  ],
                ),
                Text(
                  'No active public health warnings in Pasig City',
                  style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.secondary),
                ),
              ],
            ),
          ),
          const EcPill(label: 'Clear', tone: EcTone.green),
        ],
      ),
    );
  }

  Widget _iceCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: EcShadow.card,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: EcColors.errorContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Symbols.emergency_home, size: 20, color: EcColors.error, fill: 1),
              ),
              const SizedBox(width: 7),
              Text('Emergency (ICE)', style: EcType.headlineSm.copyWith(fontSize: 15)),
              const SizedBox(width: 5),
              const EcPill(label: 'SOS Dialers', tone: EcTone.red),
              const Spacer(),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: EcColors.surfaceHigh,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Symbols.add, size: 17, color: EcColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _iceTile(EcData.iceContacts[0], true)),
              const SizedBox(width: 8),
              Expanded(child: _iceTile(EcData.iceContacts[1], false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iceTile(IceContact contact, bool red) {
    final color = red ? EcColors.error : EcColors.secondary;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: red ? EcColors.errorContainer.withValues(alpha: 0.2) : EcColors.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(contact.icon, size: 19, color: Colors.white, fill: 1),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name, style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.onSurface)),
                Text(contact.number, style: EcType.labelSm.copyWith(fontSize: 8, color: color)),
              ],
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const Icon(Symbols.call, size: 16, color: Colors.white, fill: 1),
          ),
        ],
      ),
    );
  }

  Widget _accessibilityCard() {
    return EcCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Symbols.tune, size: 18, color: EcColors.primary, fill: 1),
              const SizedBox(width: 6),
              Text('Appearance & Accessibility', style: EcType.headlineSm.copyWith(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),
          _setting('Theme', const EcPill(label: 'Light', tone: EcTone.gray)),
          _setting(
            'Text Size',
            Row(
              children: [
                _sizeButton('A'),
                const SizedBox(width: 4),
                _sizeButton('A+', active: true),
              ],
            ),
          ),
          _setting('Motion', const EcPill(label: 'System', tone: EcTone.gray)),
        ],
      ),
    );
  }

  Widget _setting(String title, Widget trailing) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: EcColors.line)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(title, style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface))),
            trailing,
          ],
        ),
      );

  Widget _sizeButton(String label, {bool active = false}) => Container(
        width: 30,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? EcColors.primaryContainer : EcColors.surfaceLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: EcType.labelSm.copyWith(
            fontSize: 10,
            color: active ? Colors.white : EcColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _OfflineStat extends StatelessWidget {
  const _OfflineStat(this.icon, this.value, this.label);
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: EcColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: EcColors.secondary, fill: 1),
          const SizedBox(height: 2),
          Text(value, style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurface, fontWeight: FontWeight.w700)),
          Text(
            label.toUpperCase(),
            style: EcType.labelSm.copyWith(fontSize: 7, color: EcColors.muted),
          ),
        ],
      ),
    );
  }
}

