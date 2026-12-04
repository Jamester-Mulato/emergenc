import 'package:flutter/material.dart';

import '../models/ec_saved_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'directory_screen.dart';
import 'alerts_screen.dart';
import 'profile/profile_header.dart';
import 'profile/profile_models.dart';
import 'profile/profile_panels.dart';
import 'profile/profile_sheets.dart';
import 'profile/profile_widgets.dart';
import 'assistance/assistance_screen.dart';
import 'saved_screen.dart';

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
  bool _highContrast = false;
  bool _largeText = false;
  bool _reduceMotion = false;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);

    return ListView(
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        118,
      ),
      children: [
        ProfileTopBar(
          initials: state.profileInitials,
          subtitle: 'Emergency identity',
          onSettings: () => _openSettings(context),
          onShare: () => _showShareCard(context, state),
        ),
        const SizedBox(height: 14),
        EcReveal(
          child: ProfileIdentityHero(
            progress: state.profileCompleteness,
            name: state.fullName,
            initials: state.profileInitials,
            phone: state.phone,
            savedCount: state.savedFacilityIds.length,
            iceCount: state.iceContactCount,
            onEdit: () => _showMedicalId(context),
          ),
        ),
        const SizedBox(height: 16),
        ProfileSectionTitle(
          eyebrow: 'Ready',
          title: 'Emergency actions',
          subtitle: 'One tap when seconds matter.',
        ),
        _EmergencyActions(
          onMedicalId: () => _showMedicalId(context),
          onContacts: () => _showIceContacts(context, state),
          onOffline: () => _saveOfflinePack(context, state),
          onShare: () => _showShareCard(context, state),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Medical ID',
          title: 'For the responding team',
          subtitle: 'Shown only when you share it with EMS.',
        ),
        _MedicalIdCard(
          onEdit: () => _showMedicalId(context),
          bloodType: state.bloodType,
          allergies: state.allergies,
          conditions: state.conditions,
          emergencyContact:
              '${state.emergencyContactName} · ${state.emergencyContactPhone}',
          organDonor: state.organDonor,
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'In an emergency',
          title: 'People to call',
          subtitle: 'Your Medical ID contact and the people you trust.',
          trailing: Text(
            '${state.iceContactCount}',
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: EcColors.emerald700,
            ),
          ),
        ),
        _IceContactsCard(
          state: state,
          onAdd: () => _showIceContactEditor(context, state),
          onEditMedical: () => _showMedicalId(context),
          onEdit: (contact) =>
              _showIceContactEditor(context, state, existing: contact),
          onDelete: (contact) => _deleteIceContact(context, state, contact),
          onPrimary: (id) {
            state.setPrimaryContact(id);
            ecSnack(context, 'Primary emergency contact updated.');
          },
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Assistance',
          title: 'Benefits & coverage',
          subtitle: 'Your PhilHealth, insurance and beneficiary details.',
        ),
        _BenefitsCard(
          state: state,
          onEdit: () => _showBenefits(context, state),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Saved & offline',
          title: 'Ready when the signal is not',
          subtitle: 'Keep your city, guides and contacts on this phone.',
        ),
        _OfflineReadinessCard(
          state: state,
          onSave: () => _saveOfflinePack(context, state),
          onOpenSaved: () => _push(context, const CitizenSavedScreen()),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Hotlines',
          title: 'Call the right desk',
          subtitle: '911 first for a life-threatening emergency.',
        ),
        _HotlinesCard(
          onCall: (label) {
            if (label == '911') {
              showCall911Dialog(context);
            } else {
              ecSnack(context, 'Calling $label (sample).');
            }
          },
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Safety & privacy',
          title: 'What you share',
          subtitle: 'These defaults apply to every medical request.',
        ),
        ProfileSafetyPanel(
          anonymous: state.anonymousDefault,
          location: state.shareLiveLocation,
          notifications: _notifications,
          quiet: _quiet,
          onAnonymous: state.setAnonymousDefault,
          onLocation: state.setShareLiveLocation,
          onNotifications: (value) => setState(() => _notifications = value),
          onQuiet: (value) => setState(() => _quiet = value),
          onPrivacy: () => showProfilePrivacySheet(context),
        ),
        const SizedBox(height: 9),
        const ProfileHeadlinePanel(
          title: 'Mental health requests are restricted',
          body:
              'Mental health and protection cases route to the City Health mental health desk '
              'and CSWDO. Details stay limited to those desks.',
          color: EcColors.emerald800,
          soft: EcColors.mint,
          icon: Icons.shield_rounded,
        ),
        const SizedBox(height: 18),
        ProfileQuickActions(
          onDirectory: () => _push(context, const DirectoryScreen()),
          onSaved: () => _push(context, const CitizenSavedScreen()),
          onWelfare: () => _push(context, const CitizenAssistanceScreen()),
          onAlerts: () => _push(context, const CitizenAlertsScreen()),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Preferences',
          title: 'App settings',
          subtitle: 'Demo switches. Nothing changes the system.',
        ),
        ProfilePreferencesPanel(
          language: state.language,
          haptics: _haptics,
          sound: _sound,
          highContrast: _highContrast,
          largeText: _largeText,
          onLanguage: () => showProfileLanguageSheet(
            context,
            language: state.language,
            onChanged: state.setLanguage,
          ),
          onHaptics: (value) => setState(() => _haptics = value),
          onSound: (value) => setState(() => _sound = value),
          onContrast: (value) => setState(() => _highContrast = value),
          onLargeText: (value) => setState(() => _largeText = value),
          onAccessibility: () => showAccessibilitySheet(
            context,
            highContrast: _highContrast,
            largeText: _largeText,
            reduceMotion: _reduceMotion,
            onContrast: (value) => setState(() => _highContrast = value),
            onLargeText: (value) => setState(() => _largeText = value),
            onReduceMotion: (value) => setState(() => _reduceMotion = value),
          ),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'Local data',
          title: 'Your controls',
          subtitle: 'Everything here lives on this phone in the demo.',
        ),
        ProfileDataControlsPanel(
          offline: state.offline,
          onOffline: state.setOffline,
          onExport: () => showProfileExportSheet(context),
          onDelete: () => showDeleteHistoryDialog(
            context,
            onDelete: () {
              state.deleteHistory();
              ecSnack(context, 'Local report history deleted.');
            },
          ),
          onReset: () => showResetDataDialog(
            context,
            onReset: () {
              state.resetSampleData();
              ecSnack(context, 'Sample reports restored.');
            },
          ),
          onLog: () => showAccessLogSheet(context),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          eyebrow: 'About',
          title: 'EmergenC',
          subtitle: 'A design preview, not an official LGU service.',
        ),
        ProfileAboutPanel(
          onLink: (link) => showProfileAboutLinkSheet(context, link: link),
          onVersion: () => showProfileAboutLinkSheet(
            context,
            link: ProfileSample.aboutLinks.first,
          ),
        ),
        const SizedBox(height: 15),
        ProfileEmergencyCard(onCall: () => showCall911Dialog(context)),
        const SizedBox(height: 12),
        ProfileFooter(),
      ],
    );
  }

  Future<void> _showMedicalId(BuildContext context) {
    final state = EcScope.of(context);
    final name = TextEditingController(text: state.fullName);
    final phone = TextEditingController(text: state.phone);
    final allergies = TextEditingController(text: state.allergies);
    final conditions = TextEditingController(text: state.conditions);
    final medications = TextEditingController(text: state.medications);
    final contactName = TextEditingController(text: state.emergencyContactName);
    final contactPhone = TextEditingController(
      text: state.emergencyContactPhone,
    );
    var blood = state.bloodType;
    var donor = state.organDonor;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setLocal) => Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: BoxDecoration(
            color: EcColors.surface,
            borderRadius: BorderRadius.circular(EcRadius.xl),
            boxShadow: EcShadows.floating,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: EcColors.redSoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.bloodtype_rounded,
                          color: EcColors.sos,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Medical ID', style: EcTheme.h3),
                            Text(
                              'Demo details. Shared only during a request.',
                              style: EcTheme.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MedicalField(
                    controller: name,
                    label: 'Full name',
                    hint: 'Your name',
                  ),
                  _MedicalField(
                    controller: phone,
                    label: 'Phone',
                    hint: '+63 9••• ••• 204',
                  ),
                  Text(
                    'BLOOD TYPE',
                    style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final type in const [
                        'A+',
                        'A-',
                        'B+',
                        'B-',
                        'AB+',
                        'AB-',
                        'O+',
                        'O-',
                      ])
                        _BloodChip(
                          label: type,
                          selected: blood == type,
                          onTap: () => setLocal(() => blood = type),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _MedicalField(
                    controller: allergies,
                    label: 'Allergies',
                    hint: 'Penicillin, shellfish',
                  ),
                  _MedicalField(
                    controller: conditions,
                    label: 'Conditions',
                    hint: 'Asthma',
                  ),
                  _MedicalField(
                    controller: medications,
                    label: 'Medications',
                    hint: 'Salbutamol inhaler',
                  ),
                  _MedicalField(
                    controller: contactName,
                    label: 'Emergency contact',
                    hint: 'Ana Cruz',
                  ),
                  _MedicalField(
                    controller: contactPhone,
                    label: 'Contact number',
                    hint: '+63 9••• ••• 204',
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Organ donor',
                              style: EcTheme.smallStrong.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                            Text(
                              'Shown on the medical ID card.',
                              style: EcTheme.tiny.copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                      Transform.scale(
                        scale: .75,
                        child: Switch(
                          value: donor,
                          onChanged: (value) => setLocal(() => donor = value),
                          activeThumbColor: Colors.white,
                          activeTrackColor: EcColors.emerald600,
                          inactiveTrackColor: EcColors.borderStrong,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  EcSheenButton(
                    label: 'Save medical ID',
                    height: 46,
                    onPressed: () {
                      state.updateMedicalId(
                        fullName: name.text.trim(),
                        phone: phone.text.trim(),
                        bloodType: blood,
                        allergies: allergies.text.trim(),
                        conditions: conditions.text.trim(),
                        medications: medications.text.trim(),
                        emergencyContactName: contactName.text.trim(),
                        emergencyContactPhone: contactPhone.text.trim(),
                        organDonor: donor,
                      );
                      Navigator.pop(sheetContext);
                      ecSnack(context, 'Medical ID updated.');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      name.dispose();
      phone.dispose();
      allergies.dispose();
      conditions.dispose();
      medications.dispose();
      contactName.dispose();
      contactPhone.dispose();
    });
  }

  Future<void> _showBenefits(BuildContext context, EcAppState state) {
    final philhealth = TextEditingController(text: state.philhealthNumber);
    final insurance = TextEditingController(text: state.insurance);
    final notes = TextEditingController(text: state.assistanceNotes);
    var category = state.beneficiaryCategory;
    const categories = ['Adult', 'Senior', 'PWD', 'Pregnant', 'Dependent'];
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setLocal) => ProfileSheetShell(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileSheetGrip(),
                const SizedBox(height: 12),
                Text('Benefits & coverage', style: EcTheme.h3),
                const SizedBox(height: 3),
                Text(
                  'Citizen-entered until the LGU verifies it. Shared only when you choose.',
                  style: EcTheme.caption.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 12),
                _MedicalField(
                  controller: philhealth,
                  label: 'PhilHealth number',
                  hint: '12-345678901-2',
                ),
                _MedicalField(
                  controller: insurance,
                  label: 'Insurance / HMO',
                  hint: 'PhilHealth, private HMO or none',
                ),
                Text(
                  'BENEFICIARY CATEGORY',
                  style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final item in categories)
                      _BenefitChip(
                        label: item,
                        selected: category == item,
                        onTap: () => setLocal(() => category = item),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _MedicalField(
                  controller: notes,
                  label: 'Assistance notes',
                  hint: 'Anything the welfare desk should know',
                ),
                const SizedBox(height: 8),
                EcSheenButton(
                  label: 'Save benefits',
                  height: 46,
                  onPressed: () {
                    state.updateMedicalId(
                      philhealthNumber: philhealth.text.trim(),
                      insurance: insurance.text.trim(),
                      beneficiaryCategory: category,
                      assistanceNotes: notes.text.trim(),
                    );
                    Navigator.pop(sheetContext);
                    ecSnack(context, 'Benefits and coverage updated.');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showIceContacts(BuildContext context, EcAppState state) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ProfileSheetShell(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileSheetGrip(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'People to call',
                      style: EcTheme.h3.copyWith(fontSize: 18),
                    ),
                  ),
                  Text(
                    '${state.iceContactCount} contacts',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'Your Medical ID contact and the people you trust in an emergency.',
                style: EcTheme.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 10),
              _MedicalIdContactRow(
                state: state,
                onCall: () => ecSnack(
                  context,
                  'Calling ${state.emergencyContactName} (sample).',
                ),
                onEdit: () {
                  Navigator.pop(sheetContext);
                  _showMedicalId(context);
                },
              ),
              for (final contact in state.personalContacts)
                _IceContactRow(
                  contact: contact,
                  primary: state.primaryContactId == contact.id,
                  onCall: () =>
                      ecSnack(context, 'Calling ${contact.name} (sample).'),
                  onEdit: () {
                    Navigator.pop(sheetContext);
                    _showIceContactEditor(context, state, existing: contact);
                  },
                  onPrimary: () {
                    state.setPrimaryContact(contact.id);
                    Navigator.pop(sheetContext);
                  },
                  onDelete: () {
                    state.removePersonalContact(contact.id);
                    Navigator.pop(sheetContext);
                  },
                ),
              const SizedBox(height: 8),
              EcSheenButton(
                label: 'Add emergency contact',
                icon: Icons.person_add_alt_1_rounded,
                height: 44,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _showIceContactEditor(context, state);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showIceContactEditor(
    BuildContext context,
    EcAppState state, {
    EcPersonalContact? existing,
  }) {
    final name = TextEditingController(text: existing?.name ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '');
    final relation = TextEditingController(text: existing?.relation ?? '');
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ProfileSheetShell(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileSheetGrip(),
              const SizedBox(height: 12),
              Text(
                existing == null ? 'Add emergency contact' : 'Edit contact',
                style: EcTheme.h3,
              ),
              const SizedBox(height: 3),
              Text(
                'This person can be called by the receiving desk when you ask us to share your profile.',
                style: EcTheme.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 12),
              _MedicalField(controller: name, label: 'Name', hint: 'Full name'),
              _MedicalField(
                controller: phone,
                label: 'Phone',
                hint: '+63 9••• ••• 204',
              ),
              _MedicalField(
                controller: relation,
                label: 'Relationship',
                hint: 'Family, neighbor, caregiver',
              ),
              const SizedBox(height: 8),
              EcSheenButton(
                label: existing == null ? 'Add contact' : 'Save contact',
                height: 46,
                onPressed: () {
                  if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
                    ecSnack(sheetContext, 'Add a name and phone number.');
                    return;
                  }
                  final contact = EcPersonalContact(
                    id:
                        existing?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name.text.trim(),
                    phone: phone.text.trim(),
                    relation: relation.text.trim().isEmpty
                        ? 'Personal'
                        : relation.text.trim(),
                  );
                  if (existing == null) {
                    state.addPersonalContact(contact);
                    if (state.primaryContactId == null) {
                      state.setPrimaryContact(contact.id);
                    }
                  } else {
                    state.updatePersonalContact(contact);
                  }
                  Navigator.pop(sheetContext);
                  setState(() {});
                  ecSnack(context, '${contact.name} saved to ICE contacts.');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteIceContact(
    BuildContext context,
    EcAppState state,
    EcPersonalContact contact,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove emergency contact?'),
        content: Text('${contact.name} will no longer be listed for ICE.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: EcColors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      state.removePersonalContact(contact.id);
      setState(() {});
    }
  }

  Future<void> _showShareCard(BuildContext context, EcAppState state) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Share your emergency card', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'A compact summary for family or a trusted responder. You choose when to share.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: EcGradients.mint,
                borderRadius: BorderRadius.circular(EcRadius.md),
                border: Border.all(color: EcColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ProfileMiniShield(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.fullName,
                          style: EcTheme.smallStrong.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${state.bloodType} blood · ${state.conditions}',
                    style: EcTheme.small.copyWith(fontSize: 11),
                  ),
                  Text(
                    'Allergies: ${state.allergies}',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  Text(
                    'ICE: ${state.emergencyContactName} · ${state.emergencyContactPhone}',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  Text(
                    'PhilHealth: ${state.philhealthNumber}',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Share sample card',
              icon: Icons.ios_share_rounded,
              height: 44,
              onPressed: () {
                Navigator.pop(sheetContext);
                ecSnack(context, 'Demo only — nothing is shared.');
              },
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  void _saveOfflinePack(BuildContext context, EcAppState state) {
    state.saveOfflinePack();
    ecSnack(
      context,
      'Offline care pack saved: facilities, guides and contacts are ready.',
    );
  }

  void _openSettings(BuildContext context) {
    showProfileSettingsSheet(
      context,
      onNotifications: () {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<void>(builder: (_) => const CitizenAlertsScreen()),
        );
      },
      onAccessibility: () => showAccessibilitySheet(
        context,
        highContrast: _highContrast,
        largeText: _largeText,
        reduceMotion: _reduceMotion,
        onContrast: (value) => setState(() => _highContrast = value),
        onLargeText: (value) => setState(() => _largeText = value),
        onReduceMotion: (value) => setState(() => _reduceMotion = value),
      ),
      onDevices: () => showDevicesSheet(
        context,
        onDevice: (device) => showDeviceSheet(context, device: device),
      ),
      onLanguage: () {
        final state = EcScope.of(context);
        showProfileLanguageSheet(
          context,
          language: state.language,
          onChanged: state.setLanguage,
        );
      },
      onPrivacy: () => showProfilePrivacySheet(context),
    );
  }

  void _push(BuildContext context, Widget screen) {
    EcHaptics.tap();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _EmergencyActions extends StatelessWidget {
  const _EmergencyActions({
    required this.onMedicalId,
    required this.onContacts,
    required this.onOffline,
    required this.onShare,
  });

  final VoidCallback onMedicalId;
  final VoidCallback onContacts;
  final VoidCallback onOffline;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final actions = <_EmergencyActionData>[
      _EmergencyActionData(
        icon: Icons.medical_information_rounded,
        label: 'Medical ID',
        caption: 'For EMS',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        onTap: onMedicalId,
      ),
      _EmergencyActionData(
        icon: Icons.contacts_rounded,
        label: 'ICE contacts',
        caption: 'Call family',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        onTap: onContacts,
      ),
      _EmergencyActionData(
        icon: Icons.download_for_offline_rounded,
        label: 'Offline pack',
        caption: 'Save your city',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        onTap: onOffline,
      ),
      _EmergencyActionData(
        icon: Icons.ios_share_rounded,
        label: 'Share card',
        caption: 'Send to family',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
        onTap: onShare,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.4,
      children: [
        for (final action in actions) _EmergencyActionTile(data: action),
      ],
    );
  }
}

class _EmergencyActionData {
  const _EmergencyActionData({
    required this.icon,
    required this.label,
    required this.caption,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final Color color;
  final Color soft;
  final VoidCallback onTap;
}

class _EmergencyActionTile extends StatelessWidget {
  const _EmergencyActionTile({required this.data});

  final _EmergencyActionData data;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: EcRadius.md,
      border: true,
      onTap: data.onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: data.soft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(data.icon, size: 18, color: data.color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                Text(
                  data.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IceContactsCard extends StatelessWidget {
  const _IceContactsCard({
    required this.state,
    required this.onAdd,
    required this.onEditMedical,
    required this.onEdit,
    required this.onDelete,
    required this.onPrimary,
  });

  final EcAppState state;
  final VoidCallback onAdd;
  final VoidCallback onEditMedical;
  final ValueChanged<EcPersonalContact> onEdit;
  final ValueChanged<EcPersonalContact> onDelete;
  final ValueChanged<String> onPrimary;

  @override
  Widget build(BuildContext context) {
    final contacts = state.personalContacts;
    return ProfilePanel(
      padding: const EdgeInsets.all(14),
      radius: EcRadius.md,
      border: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: EcColors.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.contact_phone_rounded,
                  size: 17,
                  color: EcColors.emerald700,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency contacts',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    Text(
                      'Who the receiving desk can call',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPressable(
                onTap: onAdd,
                child: Text(
                  '+ Add',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _MedicalIdContactRow(
            state: state,
            onCall: () => ecSnack(
              context,
              'Calling ${state.emergencyContactName} (sample).',
            ),
            onEdit: onEditMedical,
          ),
          for (var i = 0; i < contacts.length; i++) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 9),
              child: Divider(height: 1, color: EcColors.hairline),
            ),
            _IceContactRow(
              contact: contacts[i],
              primary: state.primaryContactId == contacts[i].id,
              onCall: () =>
                  ecSnack(context, 'Calling ${contacts[i].name} (sample).'),
              onEdit: () => onEdit(contacts[i]),
              onDelete: () => onDelete(contacts[i]),
              onPrimary: () => onPrimary(contacts[i].id),
            ),
          ],
          if (contacts.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Add another person who should be called in an emergency.',
              style: EcTheme.tiny.copyWith(fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _MedicalIdContactRow extends StatelessWidget {
  const _MedicalIdContactRow({
    required this.state,
    required this.onCall,
    required this.onEdit,
  });

  final EcAppState state;
  final VoidCallback onCall;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final name = state.emergencyContactName.isEmpty
        ? 'Add a Medical ID contact'
        : state.emergencyContactName;
    final phone = state.emergencyContactPhone.isEmpty
        ? 'No number listed'
        : state.emergencyContactPhone;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: EcColors.violetSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            size: 18,
            color: EcColors.violet,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: EcPressable(
            onTap: onEdit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(width: 5),
                    EcPill(
                      label: state.primaryContactId == null
                          ? 'MEDICAL ID · PRIMARY'
                          : 'MEDICAL ID',
                      color: EcColors.violet,
                      soft: EcColors.violetSoft,
                      fontSize: 10.5,
                    ),
                  ],
                ),
                Text(phone, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
        ),
        EcPressable(
          onTap: onCall,
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: EcColors.mint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.call_rounded,
              size: 15,
              color: EcColors.emerald700,
            ),
          ),
        ),
      ],
    );
  }
}

class _IceContactRow extends StatelessWidget {
  const _IceContactRow({
    required this.contact,
    required this.primary,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
    required this.onPrimary,
  });

  final EcPersonalContact contact;
  final bool primary;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPrimary;

  String get _initials {
    final parts = contact.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EC';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: EcColors.mint,
            shape: BoxShape.circle,
          ),
          child: Text(
            _initials,
            style: EcTheme.smallStrong.copyWith(
              fontSize: 11.5,
              color: EcColors.emerald700,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: EcPressable(
            onTap: onEdit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                      ),
                    ),
                    if (primary) ...[
                      const SizedBox(width: 5),
                      EcPill(
                        label: 'PRIMARY',
                        color: EcColors.emerald700,
                        soft: EcColors.mint,
                        fontSize: 10.5,
                      ),
                    ],
                  ],
                ),
                Text(
                  '${contact.relation} · ${contact.phone}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ),
        PopupMenuButton<String>(
          padding: EdgeInsets.zero,
          icon: const Icon(
            Icons.more_vert_rounded,
            size: 17,
            color: EcColors.muted,
          ),
          onSelected: (value) {
            if (value == 'primary') onPrimary();
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            if (!primary)
              const PopupMenuItem(
                value: 'primary',
                child: Text('Set as primary contact'),
              ),
            const PopupMenuItem(value: 'edit', child: Text('Edit contact')),
            const PopupMenuItem(value: 'delete', child: Text('Remove contact')),
          ],
        ),
        EcPressable(
          onTap: onCall,
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: EcColors.blueSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.call_rounded,
              size: 15,
              color: EcColors.blue800,
            ),
          ),
        ),
      ],
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard({required this.state, required this.onEdit});

  final EcAppState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.all(14),
      radius: EcRadius.md,
      border: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: EcColors.amberSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 17,
                  color: EcColors.amber800,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Coverage & assistance',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    Text(
                      'Citizen-entered · LGU verification may follow',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPressable(
                onTap: onEdit,
                child: Text(
                  'Edit',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _BenefitRow(
            icon: Icons.health_and_safety_rounded,
            label: 'PhilHealth',
            value: state.philhealthNumber.isEmpty
                ? 'Not set'
                : state.philhealthNumber,
          ),
          const SizedBox(height: 8),
          _BenefitRow(
            icon: Icons.shield_rounded,
            label: 'Insurance / HMO',
            value: state.insurance.isEmpty ? 'Not set' : state.insurance,
          ),
          const SizedBox(height: 8),
          _BenefitRow(
            icon: Icons.people_alt_rounded,
            label: 'Beneficiary',
            value: state.beneficiaryCategory,
          ),
          const SizedBox(height: 9),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Text(
              state.assistanceNotes.isEmpty
                  ? 'No assistance notes yet.'
                  : state.assistanceNotes,
              style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
            ),
          ),
          const SizedBox(height: 8),
          EcPressable(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CitizenAssistanceScreen(),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Open welfare & assistance',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: EcColors.emerald700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: EcColors.emerald700),
        const SizedBox(width: 7),
        SizedBox(
          width: 92,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
          ),
        ),
      ],
    );
  }
}

class _OfflineReadinessCard extends StatelessWidget {
  const _OfflineReadinessCard({
    required this.state,
    required this.onSave,
    required this.onOpenSaved,
  });

  final EcAppState state;
  final VoidCallback onSave;
  final VoidCallback onOpenSaved;

  String get _savedLabel {
    final at = state.offlinePackSavedAt;
    if (at == null) return 'Not saved yet';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final days = today.difference(day).inDays;
    final time =
        '${at.hour % 12 == 0 ? 12 : at.hour % 12}:${at.minute.toString().padLeft(2, '0')} ${at.hour >= 12 ? 'PM' : 'AM'}';
    return days == 0 ? 'Saved today at $time' : 'Saved $days days ago';
  }

  @override
  Widget build(BuildContext context) {
    final ready = state.offlinePackSavedAt != null;
    return ProfilePanel(
      padding: const EdgeInsets.all(14),
      radius: EcRadius.md,
      border: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: EcColors.blueSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.download_for_offline_rounded,
                  size: 17,
                  color: EcColors.blue800,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offline care pack',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    Text(
                      _savedLabel,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPill(
                label: ready ? 'READY' : 'NOT SAVED',
                color: ready ? EcColors.emerald700 : EcColors.amber800,
                soft: ready ? EcColors.mint : EcColors.amberSoft,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _OfflineStat(
                value: '${state.savedFacilityIds.length}',
                label: 'Facilities',
              ),
              const SizedBox(width: 18),
              _OfflineStat(value: '3', label: 'Guides'),
              const SizedBox(width: 18),
              _OfflineStat(
                value: '${state.iceContactCount}',
                label: 'Contacts',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: ready ? 'Update pack' : 'Save offline pack',
                  icon: Icons.download_rounded,
                  height: 40,
                  onPressed: onSave,
                ),
              ),
              const SizedBox(width: 8),
              EcPressable(
                onTap: onOpenSaved,
                child: Text(
                  'Open saved items',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfflineStat extends StatelessWidget {
  const _OfflineStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(fontSize: 16, color: EcColors.ink),
        ),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class _HotlinesCard extends StatelessWidget {
  const _HotlinesCard({required this.onCall});

  final ValueChanged<String> onCall;

  @override
  Widget build(BuildContext context) {
    final rows = <_HotlineData>[
      _HotlineData(
        label: '911',
        detail: 'National emergency line',
        icon: Icons.emergency_rounded,
        color: EcColors.sos,
        soft: EcColors.sosSoft,
      ),
      _HotlineData(
        label: 'City Health Office / EMS',
        detail: 'Ambulance and response desk · sample',
        icon: Icons.emergency_share_rounded,
        color: EcColors.emerald700,
        soft: EcColors.mint,
      ),
      _HotlineData(
        label: 'Mental health desk',
        detail: 'Crisis and counseling desk · sample',
        icon: Icons.support_agent_rounded,
        color: EcColors.violet,
        soft: EcColors.violetSoft,
      ),
      _HotlineData(
        label: 'Red Cross 143',
        detail: 'Emergency support and first aid · sample',
        icon: Icons.health_and_safety_rounded,
        color: EcColors.red,
        soft: EcColors.redSoft,
      ),
    ];
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      radius: EcRadius.md,
      border: true,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: EcColors.hairline),
            _HotlineRow(data: rows[i], onTap: () => onCall(rows[i].label)),
          ],
        ],
      ),
    );
  }
}

class _HotlineData {
  const _HotlineData({
    required this.label,
    required this.detail,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final String detail;
  final IconData icon;
  final Color color;
  final Color soft;
}

class _HotlineRow extends StatelessWidget {
  const _HotlineRow({required this.data, required this.onTap});

  final _HotlineData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: data.soft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, size: 17, color: data.color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                Text(
                  data.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          EcPressable(
            onTap: onTap,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: data.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.call_rounded, size: 15, color: data.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitChip extends StatelessWidget {
  const _BenefitChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        height: 31,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _MedicalIdCard extends StatelessWidget {
  const _MedicalIdCard({
    required this.onEdit,
    required this.bloodType,
    required this.allergies,
    required this.conditions,
    required this.emergencyContact,
    required this.organDonor,
  });

  final VoidCallback onEdit;
  final String bloodType;
  final String allergies;
  final String conditions;
  final String emergencyContact;
  final bool organDonor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: EcColors.redSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bloodtype_rounded,
                      size: 12,
                      color: EcColors.sos,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'MEDICAL ID',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: EcColors.sos,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              EcPressable(
                onTap: onEdit,
                child: Text(
                  'Edit',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3D0806), Color(0xFFB42318)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  bloodType,
                  style: EcTheme.number.copyWith(
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Blood type',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                    Text(
                      '$conditions · ${allergies.split(',').first} allergy',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (organDonor)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: EcColors.mint,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              'ORGAN DONOR',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: EcColors.emerald700,
                              ),
                            ),
                          ),
                        if (organDonor) const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Sample profile',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: EcColors.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Column(
              children: [
                _MedicalIdRow(
                  icon: Icons.warning_amber_rounded,
                  label: 'Allergies',
                  value: allergies,
                ),
                const SizedBox(height: 6),
                _MedicalIdRow(
                  icon: Icons.monitor_heart_rounded,
                  label: 'Conditions',
                  value: conditions,
                ),
                const SizedBox(height: 6),
                _MedicalIdRow(
                  icon: Icons.contact_phone_rounded,
                  label: 'Contact',
                  value: emergencyContact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Shared only when you confirm during an active request.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _MedicalIdRow extends StatelessWidget {
  const _MedicalIdRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: EcColors.muted),
        const SizedBox(width: 5),
        SizedBox(
          width: 62,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: EcColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}

class _BloodChip extends StatelessWidget {
  const _BloodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        width: 44,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _MedicalField extends StatelessWidget {
  const _MedicalField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            style: EcTheme.small.copyWith(fontSize: 10.5),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: EcTheme.small.copyWith(
                fontSize: 10.5,
                color: EcColors.mutedSoft,
              ),
              filled: true,
              fillColor: EcColors.surface2,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.emerald500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
