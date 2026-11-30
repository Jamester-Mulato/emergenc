import 'package:flutter/material.dart';

import '../models/ec_saved_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart'
    show ecSnack, EcButton, EcButtonStyle;
import 'directory_screen.dart';
import 'care/care_data.dart';
import 'saved_screen.dart';

/// The You surface: a small profile, personal emergency contacts, preferences
/// and privacy. It deliberately is not a medical record or a case file.
class CitizenProfileScreen extends StatefulWidget {
  const CitizenProfileScreen({super.key});

  @override
  State<CitizenProfileScreen> createState() => _CitizenProfileScreenState();
}

class _CitizenProfileScreenState extends State<CitizenProfileScreen> {
  bool _notifications = true;
  bool _quiet = false;
  bool _haptics = true;
  bool _sound = true;
  bool _largeText = false;
  bool _reduceMotion = false;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final savedCount = state.savedFacilityIds.length;

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
      children: [
        Row(
          children: [
            Text('You', style: EcTheme.h1.copyWith(fontSize: 26)),
            const Spacer(),
            EcIconCircleButton(
              icon: Icons.settings_outlined,
              onTap: () => _openPreferences(context),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Profile, saved items, preferences and privacy.',
          style: EcTheme.caption,
        ),
        const SizedBox(height: 16),
        _IdentityCard(
          state: state,
          onEdit: () => _editIdentity(context, state),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Emergency contacts',
          icon: Icons.contact_emergency_outlined,
          trailing: TextButton.icon(
            onPressed: () => _addContact(context, state),
            icon: const Icon(Icons.add_rounded, size: 15),
            label: const Text('Add'),
          ),
          child: Column(
            children: [
              if (state.personalContacts.isEmpty)
                Text(
                  'No personal contacts yet. Add someone you trust so their '
                  'number is one tap away.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              for (final contact in state.personalContacts)
                _contactRow(context, state, contact),
              const Divider(height: 18),
              _linkRow(
                icon: Icons.contact_phone_rounded,
                title: 'Verified hospital and agency contacts',
                subtitle: 'Published by the City Health Office',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DirectoryScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Saved & offline',
          icon: Icons.bookmark_border_rounded,
          child: Column(
            children: [
              _statRow('Saved facilities', '$savedCount'),
              _statRow(
                'Saved programmes',
                '${state.savedProgrammeIds.length}',
              ),
              _statRow(
                'Last data sync',
                (state.offlinePackSavedAt ?? CareData.lastSyncedAt) == null
                    ? 'Not synced yet'
                    : _date(state.offlinePackSavedAt ?? CareData.lastSyncedAt!),
              ),
              const SizedBox(height: 6),
              _linkRow(
                icon: Icons.bookmark_rounded,
                title: 'Open saved items',
                subtitle:
                    '$savedCount facilities · ${state.savedProgrammeIds.length} programmes',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      backgroundColor: EcColors.bg,
                      appBar: AppBar(
                        title: const Text('Saved items'),
                        backgroundColor: EcColors.surface,
                        foregroundColor: EcColors.ink,
                      ),
                      body: SafeArea(child: CitizenSavedScreen()),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: EcButton(
                  label: 'Refresh published data',
                  icon: Icons.refresh_rounded,
                  style: EcButtonStyle.secondary,
                  height: 42,
                  onPressed: () async {
                    await state.refreshCitizenData();
                    if (!context.mounted) return;
                    ecSnack(
                      context,
                      CareData.dataLabel,
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${CareData.dataLabel}. Cached facilities and assistance remain '
                'available without internet; the last sync date is always shown.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Preferences',
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              _toggle('Notifications', _notifications, (v) {
                setState(() => _notifications = v);
              }),
              _toggle('Quiet hours', _quiet, (v) {
                setState(() => _quiet = v);
              }),
              _toggle('Sound', _sound, (v) {
                setState(() => _sound = v);
              }),
              _toggle('Haptics', _haptics, (v) {
                setState(() => _haptics = v);
              }),
              _toggle('Large text', _largeText, (v) {
                setState(() => _largeText = v);
              }),
              _toggle('Reduce motion', _reduceMotion, (v) {
                setState(() => _reduceMotion = v);
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Privacy & permissions',
          icon: Icons.lock_outline_rounded,
          child: Column(
            children: [
              _toggle(
                'Browse without an account',
                state.anonymousDefault,
                state.setAnonymousDefault,
              ),
              _toggle(
                'Use my location for map and routes',
                state.shareLiveLocation,
                state.setShareLiveLocation,
              ),
              const SizedBox(height: 6),
              Text(
                'Location is used to show nearby published facilities and to '
                'calculate a road route. It is not shared with anyone and does '
                'not create a request.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'About EmergenC',
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EmergenC publishes verified healthcare facility information, '
                'directions and assistance programmes for Cabadbaran City.',
                style: EcTheme.body.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 8),
              Text(
                '911 remains the emergency line. EmergenC does not receive '
                'requests, dispatch responders or track a response. Information '
                'is maintained by the City Health Office and facility operators.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0 · Sample build',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contactRow(
    BuildContext context,
    EcAppState state,
    EcPersonalContact contact,
  ) {
    final primary = state.primaryContactId == contact.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              contact.name.isEmpty ? '?' : contact.name[0].toUpperCase(),
              style: EcTheme.smallStrong.copyWith(color: EcColors.emerald700),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                Text(
                  '${contact.relation} · ${contact.phone}',
                  style: EcTheme.tiny.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: primary ? 'Primary contact' : 'Make primary',
            onPressed: () => state.setPrimaryContact(primary ? null : contact.id),
            icon: Icon(
              primary
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              size: 18,
              color: primary ? EcColors.amber800 : EcColors.muted,
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: () => state.removePersonalContact(contact.id),
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 17,
              color: EcColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _linkRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return EcPressable(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 17, color: EcColors.emerald700),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 11)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18, color: EcColors.muted),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: EcTheme.body.copyWith(fontSize: 11)),
          ),
          Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: EcTheme.body.copyWith(fontSize: 11)),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: EcColors.emerald700,
          ),
        ],
      ),
    );
  }

  Future<void> _editIdentity(BuildContext context, EcAppState state) async {
    final name = TextEditingController(text: state.fullName);
    final phone = TextEditingController(text: state.phone);
    final language = ValueNotifier<String>(state.language);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your details', style: EcTheme.h3),
            const SizedBox(height: 4),
            Text(
              'Only what the app needs. No medical record, no case file.',
              style: EcTheme.caption,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile number',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<String>(
              valueListenable: language,
              builder: (context, value, _) => DropdownButtonFormField<String>(
                initialValue: value,
                items: const [
                  DropdownMenuItem(value: 'English', child: Text('English')),
                  DropdownMenuItem(value: 'Filipino', child: Text('Filipino')),
                  DropdownMenuItem(value: 'Cebuano', child: Text('Cebuano')),
                ],
                onChanged: (v) => language.value = v ?? 'English',
                decoration: const InputDecoration(
                  labelText: 'Language',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 14),
            EcButton(
              label: 'Save',
              height: 46,
              onPressed: () {
                state.updateProfile(
                  fullName: name.text.trim(),
                  phone: phone.text.trim(),
                  language: language.value,
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addContact(BuildContext context, EcAppState state) async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final relation = TextEditingController(text: 'Family');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add a contact', style: EcTheme.h3),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relation,
              decoration: const InputDecoration(
                labelText: 'Relationship',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            EcButton(
              label: 'Add contact',
              height: 46,
              onPressed: () {
                if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
                  ecSnack(context, 'A name and phone are required.');
                  return;
                }
                state.addPersonalContact(
                  EcPersonalContact(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name.text.trim(),
                    phone: phone.text.trim(),
                    relation: relation.text.trim().isEmpty
                        ? 'Personal'
                        : relation.text.trim(),
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openPreferences(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('App preferences', style: EcTheme.h3),
              const SizedBox(height: 8),
              Text(
                'Notification, text size and motion settings live here in the '
                'full build. This sample uses the device defaults.',
                style: EcTheme.caption,
              ),
              const SizedBox(height: 12),
              EcButton(
                label: 'Close',
                style: EcButtonStyle.secondary,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.state, required this.onEdit});

  final EcAppState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: EcGradients.hero,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .35)),
            ),
            child: Text(
              state.profileInitials,
              style: EcTheme.h3.copyWith(color: Colors.white, fontSize: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h3.copyWith(color: Colors.white, fontSize: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  state.phone,
                  style: EcTheme.tiny.copyWith(
                    color: Colors.white.withValues(alpha: .8),
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 12,
                      color: Colors.white.withValues(alpha: .8),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Private to this device',
                        style: EcTheme.tiny.copyWith(
                          color: Colors.white.withValues(alpha: .8),
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: EcColors.emerald700),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 12),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

String _date(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')} '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';
