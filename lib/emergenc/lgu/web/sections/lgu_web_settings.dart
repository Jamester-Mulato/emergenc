import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';

/// Settings owns the publication rules, the citizen-app composition and the
/// routing configuration. It does not manage emergency operations.
class LguWebSettingsScreen extends StatefulWidget {
  const LguWebSettingsScreen({super.key});

  @override
  State<LguWebSettingsScreen> createState() => _LguWebSettingsScreenState();
}

class _LguWebSettingsScreenState extends State<LguWebSettingsScreen> {
  int _tab = 0;
  static const _tabs = ['Publication', 'Citizen app', 'Routing'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        LguWebSectionTitle(
          eyebrow: 'LGU · verifier',
          title: 'Settings',
          subtitle:
              'How verified information becomes the citizen app: freshness, '
              'composition, and routing behaviour.',
          trailing: LguWebAction(
            label: 'Publish manifest',
            icon: Icons.publish_rounded,
            primary: true,
            onPressed: () => ecSnack(
              context,
              'Manifest v2026.11.29-3 published (sample).',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (var i = 0; i < _tabs.length; i++)
              GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: LguWebChip(
                  label: _tabs[i],
                  color: _tab == i ? Colors.white : EcColors.inkSoft,
                  soft: _tab == i ? EcColors.emerald700 : EcColors.surface2,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_tab == 0) const _PublicationTab(),
        if (_tab == 1) const _CompositionTab(),
        if (_tab == 2) const _RoutingTab(),
      ],
    );
  }
}

class _PublicationTab extends StatelessWidget {
  const _PublicationTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          title: 'Freshness rules',
          subtitle:
              'Fast-changing facts expire. When they do, the citizen sees '
              '"not confirmed" rather than an old value presented as live.',
          child: Column(
            children: const [
              _RuleRow(
                label: 'ER operational status',
                value: 'Expires after 60 minutes',
                note: 'Facility operator confirms or updates.',
              ),
              _RuleRow(
                label: 'Admission acceptance',
                value: 'Expires after 2 hours',
                note: 'Operator-reported only.',
              ),
              _RuleRow(
                label: 'Ambulance availability',
                value: 'Expires after 2 hours',
                note: 'Availability indicator, not dispatch.',
              ),
              _RuleRow(
                label: 'Structural facility facts',
                value: 'Review every 180 days',
                note: 'CHO owns identity, location, contacts, services.',
              ),
              _RuleRow(
                label: 'Assistance programme',
                value: 'Re-check every 180 days',
                note: 'Discovered items expire faster until verified.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Publication states',
          subtitle: 'Nothing reaches citizens without an explicit state.',
          child: Column(
            children: const [
              _RuleRow(
                label: 'Draft',
                value: 'Not visible',
                note: 'Created or edited, not yet verified.',
              ),
              _RuleRow(
                label: 'Verified',
                value: 'Not visible',
                note: 'Evidence checked; awaiting publication.',
              ),
              _RuleRow(
                label: 'Published',
                value: 'Visible in the app',
                note: 'Served through the facility read models.',
              ),
              _RuleRow(
                label: 'Archived',
                value: 'Hidden',
                note: 'Retained for audit; never shown as current.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Guardrails',
          subtitle: 'These are enforced by the backend, not just the console.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Bullet('No stale status is ever labelled live.'),
              _Bullet('No ETA, bed count or wait time is invented.'),
              _Bullet('A missing entrance coordinate is shown as unconfirmed.'),
              _Bullet('Unknown availability stays unknown.'),
              _Bullet('Facility visibility never depends on a live ER status.'),
              _Bullet('Operational status is attributed to the operator.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompositionTab extends StatelessWidget {
  const _CompositionTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          title: 'Published manifest',
          subtitle:
              'The citizen app renders registered native components from this '
              'manifest. The backend never sends executable UI code.',
          child: Column(
            children: [
              Row(
                children: [
                  LguWebChip(
                    label: 'v2026.11.29-3',
                    color: EcColors.emerald700,
                    soft: EcColors.mint,
                  ),
                  const SizedBox(width: 6),
                  LguWebChip(
                    label: 'Published 2h ago',
                    color: EcColors.muted,
                    soft: EcColors.surface2,
                    fontSize: 9,
                  ),
                  const Spacer(),
                  LguWebAction(
                    label: 'Roll back to v2026.11.22-2',
                    icon: Icons.history_rounded,
                    onPressed: () => ecSnack(
                      context,
                      'Rolled back to the previous manifest (sample).',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _ScreenRow(
                screen: 'Care',
                sections: 'Search · Service filters · Facility cards',
                enabled: true,
              ),
              const _ScreenRow(
                screen: 'Map',
                sections: 'Facility markers · Entrance pins · Route',
                enabled: true,
              ),
              const _ScreenRow(
                screen: 'Saved',
                sections: 'Saved facilities · Saved programmes',
                enabled: true,
              ),
              const _ScreenRow(
                screen: 'You',
                sections: 'Profile · Preferences · Privacy',
                enabled: true,
              ),
              const _ScreenRow(
                screen: 'Assistance',
                sections: 'Programme search · Programme detail',
                enabled: true,
              ),
              const _ScreenRow(
                screen: 'Emergency',
                sections: 'Call 911 · Verified contacts',
                enabled: true,
                locked: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Composition rules',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Bullet('Typed schema with an explicit version.'),
              _Bullet('Registered component types only; unknown types are skipped.'),
              _Bullet('Data bindings validated against published records.'),
              _Bullet('No raw HTML, JavaScript, or arbitrary Flutter code.'),
              _Bullet('No server-defined fixed pixel positioning.'),
              _Bullet('The app caches the last known-good manifest.'),
              _Bullet('Cached content is labelled as cached, never as live.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoutingTab extends StatelessWidget {
  const _RoutingTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          title: 'Road routing to a facility entrance',
          subtitle:
              'Routing means guiding a citizen to care. It is not dispatch and '
              'it never tracks a responder.',
          child: Column(
            children: const [
              _RuleRow(
                label: 'Provider',
                value: 'Mapbox Directions',
                note: 'Road-network geometry only.',
              ),
              _RuleRow(
                label: 'Destination',
                value: 'Entrance coordinate',
                note: 'Falls back to the building pin when unset.',
              ),
              _RuleRow(
                label: 'Fallback',
                value: 'Shown as unconfirmed',
                note: 'Never presented as the verified entrance.',
              ),
              _RuleRow(
                label: 'On failure',
                value: '"Route unavailable"',
                note: 'No straight-line substitute unless labelled.',
              ),
              _RuleRow(
                label: 'Distance & ETA',
                value: 'Provider-supplied only',
                note: 'Never estimated locally and labelled as road data.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'What this configuration cannot do',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Bullet('Dispatch an ambulance or assign a responder.'),
              _Bullet('Show a live unit position or a response ETA.'),
              _Bullet('Track a case or open a response timeline.'),
              _Bullet('Replace 911.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      padding: const EdgeInsets.all(15),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 12.5)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
          ],
        ],
      ),
      child: child,
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.label,
    required this.value,
    required this.note,
  });

  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
            ),
          ),
          SizedBox(
            width: 170,
            child: Text(
              value,
              style: EcTheme.body.copyWith(fontSize: 10.5),
            ),
          ),
          Expanded(
            child: Text(note, style: EcTheme.tiny.copyWith(fontSize: 9.5)),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 4, color: EcColors.emerald500),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: EcTheme.body.copyWith(fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenRow extends StatelessWidget {
  const _ScreenRow({
    required this.screen,
    required this.sections,
    required this.enabled,
    this.locked = false,
  });

  final String screen;
  final String sections;
  final bool enabled;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(Icons.drag_indicator_rounded, size: 14, color: EcColors.muted),
          const SizedBox(width: 6),
          SizedBox(
            width: 90,
            child: Text(
              screen,
              style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
            ),
          ),
          Expanded(
            child: Text(
              sections,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 9.5),
            ),
          ),
          LguWebChip(
            label: locked ? 'Required' : (enabled ? 'Visible' : 'Hidden'),
            color: enabled ? EcColors.emerald700 : EcColors.muted,
            soft: enabled ? EcColors.mint : EcColors.surface2,
            fontSize: 8,
          ),
        ],
      ),
    );
  }
}
