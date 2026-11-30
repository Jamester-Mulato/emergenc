import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _avatar;
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _notifyVerification = true;
  bool _notifyPublish = true;
  bool _notifyOperator = true;
  bool _compact = false;
  bool _loadedProfile = false;

  static const _prefsNotifyVerification = 'emergenc.lgu.notify.verification';
  static const _prefsNotifyPublish = 'emergenc.lgu.notify.publish';
  static const _prefsNotifyOperator = 'emergenc.lgu.notify.operator';
  static const _prefsCompact = 'emergenc.lgu.appearance.compact';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _avatar = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedProfile) {
      final user = LguScope.of(context).user;
      _name.text = user?.fullName ?? '';
      _avatar.text = user?.avatarUrl ?? '';
      _loadedProfile = true;
      _loadPreferences();
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notifyVerification =
          prefs.getBool(_prefsNotifyVerification) ?? _notifyVerification;
      _notifyPublish = prefs.getBool(_prefsNotifyPublish) ?? _notifyPublish;
      _notifyOperator = prefs.getBool(_prefsNotifyOperator) ?? _notifyOperator;
      _compact = prefs.getBool(_prefsCompact) ?? _compact;
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsNotifyVerification, _notifyVerification);
    await prefs.setBool(_prefsNotifyPublish, _notifyPublish);
    await prefs.setBool(_prefsNotifyOperator, _notifyOperator);
    await prefs.setBool(_prefsCompact, _compact);
  }

  @override
  void dispose() {
    _name.dispose();
    _avatar.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final user = controller.user;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Settings', style: EcTheme.h2),
              const SizedBox(height: 2),
              Text(
                'LGU account and dashboard personalisation only. Facility and '
                'assistance management stays in their own sections.',
                style: EcTheme.small,
              ),
              const SizedBox(height: 14),
              _card(
                'Officer profile',
                Icons.badge_outlined,
                [
                  Row(
                    children: [
                      _avatarWidget(user),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user?.email ?? '', style: EcTheme.body),
                            Text(
                              user?.role.label ?? '',
                              style: EcTheme.small,
                            ),
                            const SizedBox(height: 4),
                            EcPill(
                              label: controller.isDemo
                                  ? 'Local demo session'
                                  : 'Hosted Supabase session',
                              color: controller.isDemo
                                  ? EcColors.amber800
                                  : EcColors.emerald700,
                              soft: controller.isDemo
                                  ? EcColors.amberSoft
                                  : EcColors.mint,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  LguField(
                    label: 'Display name',
                    controller: _name,
                    hint: 'Shown in the dashboard header',
                  ),
                  LguField(
                    label: 'Profile image URL',
                    controller: _avatar,
                    hint: 'Leave blank to use your initials',
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: EcButton(
                      label: controller.busy ? 'Saving…' : 'Save profile',
                      icon: Icons.save_rounded,
                      height: 42,
                      expanded: false,
                      onPressed: controller.busy
                          ? null
                          : () async {
                              final name = _name.text.trim();
                              if (name.isEmpty) {
                                _snack('Display name cannot be empty.');
                                return;
                              }
                              try {
                                await controller.updateProfile(
                                  name,
                                  avatarUrl: _avatar.text.trim(),
                                );
                                _snack('Profile updated.');
                              } catch (_) {
                                _snack(controller.error ?? 'Update failed.');
                              }
                            },
                    ),
                  ),
                ],
              ),
              _card(
                'Password and account security',
                Icons.lock_outline_rounded,
                [
                  Text(
                    controller.isDemo
                        ? 'Passwords stay on this device in local demo mode. '
                              'Hosted mode uses Supabase Auth and never stores a password in the app.'
                        : 'Password changes are handled by Supabase Auth for the signed-in officer.',
                    style: EcTheme.small.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  LguField(
                    label: 'Current password',
                    controller: _currentPassword,
                    hint: 'Required to change your password',
                  ),
                  LguField(
                    label: 'New password',
                    controller: _newPassword,
                    hint: 'At least 8 characters',
                  ),
                  LguField(
                    label: 'Confirm new password',
                    controller: _confirmPassword,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: EcButton(
                      label: controller.busy ? 'Updating…' : 'Change password',
                      icon: Icons.password_rounded,
                      style: EcButtonStyle.secondary,
                      height: 42,
                      expanded: false,
                      onPressed: controller.busy
                          ? null
                          : () async {
                              if (_newPassword.text != _confirmPassword.text) {
                                _snack('New passwords do not match.');
                                return;
                              }
                              try {
                                await controller.changePassword(
                                  _currentPassword.text,
                                  _newPassword.text,
                                );
                                _currentPassword.clear();
                                _newPassword.clear();
                                _confirmPassword.clear();
                                _snack('Password updated.');
                              } catch (_) {
                                _snack(controller.error ?? 'Update failed.');
                              }
                            },
                    ),
                  ),
                ],
              ),
              _card(
                'Notifications',
                Icons.notifications_none_rounded,
                [
                  EcToggleRow(
                    title: 'Verification queue',
                    subtitle: 'Records submitted for CHO review',
                    value: _notifyVerification,
                    onChanged: (value) {
                      setState(() => _notifyVerification = value);
                      _savePreferences();
                    },
                  ),
                  EcToggleRow(
                    title: 'Publication reminders',
                    subtitle: 'Verified records waiting to be published',
                    value: _notifyPublish,
                    onChanged: (value) {
                      setState(() => _notifyPublish = value);
                      _savePreferences();
                    },
                  ),
                  EcToggleRow(
                    title: 'Operator submissions',
                    subtitle: 'Updates submitted by facility operators',
                    value: _notifyOperator,
                    onChanged: (value) {
                      setState(() => _notifyOperator = value);
                      _savePreferences();
                    },
                  ),
                ],
              ),
              _card(
                'Dashboard appearance',
                Icons.tune_rounded,
                [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Comfortable spacing is the default. Compact mode fits '
                          'more rows on a small laptop.',
                          style: EcTheme.small,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Comfortable')),
                          ButtonSegment(value: true, label: Text('Compact')),
                        ],
                        selected: {_compact},
                        onSelectionChanged: (value) {
                          setState(() => _compact = value.first);
                          _savePreferences();
                        },
                      ),
                    ],
                  ),
                ],
              ),
              _card(
                'Session',
                Icons.devices_rounded,
                [
                  _sessionRow(
                    label: controller.isDemo ? 'This browser (demo)' : 'This browser',
                    detail:
                        '${user?.email ?? ''} · ${controller.isDemo ? 'Local demo' : 'Supabase'}',
                    current: true,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: EcButton(
                      label: 'Sign out',
                      icon: Icons.logout_rounded,
                      style: EcButtonStyle.dangerOutline,
                      height: 42,
                      expanded: false,
                      onPressed: () => controller.signOut(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(String title, IconData icon, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EcCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: EcColors.emerald50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: EcColors.emerald700),
                ),
                const SizedBox(width: 10),
                Text(title, style: EcTheme.h3.copyWith(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _avatarWidget(LguUser? user) {
    final url = _avatar.text.trim().isNotEmpty
        ? _avatar.text.trim()
        : (user?.avatarUrl ?? '');
    if (url.isEmpty) {
      return EcAvatar(label: _initials(user?.fullName ?? 'LGU'), size: 56);
    }
    return ClipOval(
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            EcAvatar(label: _initials(user?.fullName ?? 'LGU'), size: 56),
      ),
    );
  }

  Widget _sessionRow({
    required String label,
    required String detail,
    required bool current,
  }) {
    return EcCard(
      color: EcColors.canvasAlt,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(
            Icons.laptop_mac_rounded,
            size: 18,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: EcTheme.body.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(detail, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
              ],
            ),
          ),
          if (current)
            const EcPill(
              label: 'Current',
              color: EcColors.emerald700,
              soft: EcColors.mint,
            ),
        ],
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'LGU';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
