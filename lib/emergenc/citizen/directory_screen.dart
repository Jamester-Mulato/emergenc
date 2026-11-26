import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'directory/directory_models.dart';
import 'directory/directory_sheets.dart';
import 'directory/directory_widgets.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<DirectoryContact> _visible(DirectoryGroup group) {
    final q = _query.trim().toLowerCase();
    return group.contacts.where((contact) {
      if (q.isEmpty) return true;
      return contact.name.toLowerCase().contains(q) ||
          contact.number.toLowerCase().contains(q) ||
          contact.hours.toLowerCase().contains(q);
    }).toList();
  }

  int get _visibleCount => DirectorySample.groups.fold<int>(
    0,
    (sum, group) => sum + _visible(group).length,
  );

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
          const EcTopBar(
            eyebrow: 'Saved on this phone',
            title: 'Hospitals & hotlines',
            subtitle: 'Hospitals, EMS and 911 — works offline',
            showBack: true,
          ),
          EcReveal(
            child: DirectoryHero(
              onCall911: () => showCall911Dialog(context),
              onOffline: () => showDirectoryOfflineSheet(context),
            ),
          ),
          const SizedBox(height: 14),
          EcSearchField(
            controller: _search,
            hint: 'Search hospitals or numbers',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                _visibleCount == 1 ? '1 contact' : '$_visibleCount contacts',
                style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              Text('stored locally', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 10),
          const EcNotice(
            message:
                'Local contact numbers are placeholders shown as [set by LGU]. '
                'National lines are public. No call is placed from this demo.',
            icon: Icons.download_done_rounded,
            color: EcColors.emerald800,
            soft: EcColors.mint,
          ),
          const SizedBox(height: 16),
          for (var g = 0; g < DirectorySample.groups.length; g++)
            DirectoryGroupCard(
              group: DirectorySample.groups[g],
              contacts: _visible(DirectorySample.groups[g]),
              onContact: (contact) => _openContact(context, contact),
              onGroup: () => showDirectoryGroupSheet(
                context,
                group: DirectorySample.groups[g],
                onContact: (contact) => _openContact(context, contact),
              ),
            ),
          if (_visibleCount == 0)
            DirectoryPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 26,
                    color: EcColors.mutedSoft,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'No contacts matched',
                    style: EcTheme.h3.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Try a different word or check the spelling.',
                    textAlign: TextAlign.center,
                    style: EcTheme.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          DirectorySectionTitle(
            eyebrow: 'Personal safety',
            title: 'Trusted contacts',
            subtitle: 'People you want notified after an emergency.',
          ),
          DirectoryPanel(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                EcIconTile(
                  icon: Icons.person_add_alt_1_rounded,
                  color: EcColors.teal,
                  soft: EcColors.medSoft,
                  size: 38,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a trusted contact',
                        style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Demo only — no contact is stored or shared.',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                EcPressable(
                  onTap: () => showDirectoryAddSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.mint,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: EcColors.border),
                    ),
                    child: Text(
                      'Add',
                      style: EcTheme.label.copyWith(
                        fontSize: 10.5,
                        color: EcColors.emerald700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DirectoryFooter(),
        ],
      ),
    );
  }

  Future<void> _openContact(
    BuildContext context,
    DirectoryContact contact,
  ) async {
    await showDirectoryContactSheet(
      context,
      contact: contact,
      onCall: () => _call(context, contact.name, contact.number),
    );
  }

  Future<void> _call(BuildContext context, String name, String number) async {
    if (name.toLowerCase().contains('911') || number == '911') {
      await showCall911Dialog(context);
      return;
    }
    if (number == '132') {
      ecSnack(context, 'Demo only - 132 would be dialed.');
      return;
    }
    await showDirectoryCallSheet(
      context,
      name: name,
      number: number,
      onConfirm: () => ecSnack(context, 'Demo only — your dialer would open.'),
    );
  }
}
