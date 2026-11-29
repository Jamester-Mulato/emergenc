import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_headers.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_mapbox.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'care/facility_profile.dart';
import 'care/route_service.dart';
import 'location/puck_engine.dart';
import 'profile/profile_widgets.dart';

/// The citizen-facing facility record.
///
/// It presents the LGU-owned identity, live open status, routed distance,
/// service-level availability, public navigation information and the audit
/// trail behind the listing. Route distance and drive time are recalculated
/// from the live GPS puck; when GPS or the route is unavailable they show a
/// dash instead of the catalogue's static sample distance.
class CareFacilityScreen extends StatefulWidget {
  const CareFacilityScreen({super.key, required this.facility});

  final CareFacility facility;

  @override
  State<CareFacilityScreen> createState() => _CareFacilityScreenState();
}

class _CareFacilityScreenState extends State<CareFacilityScreen> {
  final EcMapboxController _mapController = EcMapboxController();
  final ValueNotifier<EcMapPuck?> _puck = ValueNotifier<EcMapPuck?>(null);

  CareRoutePath? _route;
  bool _routeLoading = false;
  bool _hasFix = false;
  DateTime? _lastRouteAt;
  double? _originLat;
  double? _originLng;
  int _routeRequest = 0;
  Timer? _clock;

  /// Stable timestamp for the sample LGU field visit. It must not creep
  /// forward every time the live open-status timer rebuilds the screen.
  late final DateTime _recordAt = DateTime.now().subtract(
    const Duration(hours: 2, minutes: 10),
  );

  CareFacility get facility => widget.facility;

  @override
  void initState() {
    super.initState();
    PuckEngine.instance.point.addListener(_onPuck);
    PuckEngine.instance.start();
    _onPuck();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _routeRequest++;
    PuckEngine.instance.point.removeListener(_onPuck);
    _puck.dispose();
    super.dispose();
  }

  void _onPuck() {
    final point = PuckEngine.instance.point.value;
    if (!mounted) return;
    final hadFix = _hasFix;
    _hasFix = point != null;
    _puck.value = point == null
        ? null
        : EcMapPuck(
            lat: point.lat,
            lng: point.lng,
            accuracy: point.accuracy,
            heading: point.heading,
          );
    if (hadFix != _hasFix) setState(() {});
    if (point == null) return;

    final moved =
        _originLat == null ||
        _originLng == null ||
        haversineKm(_originLat!, _originLng!, point.lat, point.lng) > .045;
    final due =
        _lastRouteAt == null ||
        DateTime.now().difference(_lastRouteAt!) > const Duration(seconds: 10);
    if (_routeLoading || (!moved && _route != null) || !due) return;
    unawaited(_fetchRoute(point.lat, point.lng));
  }

  Future<void> _fetchRoute(double fromLat, double fromLng) async {
    if (!facility.hasPlot) return;
    final request = ++_routeRequest;
    if (mounted) setState(() => _routeLoading = true);
    final path = await CareRouteService.fetch(
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: facility.lat,
      toLng: facility.lng,
    );
    if (!mounted || request != _routeRequest) return;
    setState(() {
      _route = path;
      _routeLoading = false;
      _lastRouteAt = DateTime.now();
      _originLat = fromLat;
      _originLng = fromLng;
    });
    if (path != null) {
      // Treat the whole live route like an image: every vertex participates in
      // the bounds, so the trail is centred both horizontally and vertically
      // and the camera zooms out whenever it would otherwise overflow.
      _mapController.fitPoints([
        EcGeoPoint(fromLat, fromLng, EcColors.emerald600),
        for (final point in path.points)
          EcGeoPoint(point.lat, point.lng, EcColors.emerald600),
        EcGeoPoint(
          facility.lat,
          facility.lng,
          facility.kind.color,
          icon: facility.kind.icon,
        ),
      ]);
    }
  }

  String get _distanceLabel {
    final km = _route?.distanceKm;
    if (km == null) return '—';
    return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
  }

  String get _driveLabel {
    final minutes = _route?.minutes;
    return minutes == null ? '—' : '$minutes min';
  }

  void _toggleSave() {
    final state = EcScope.of(context);
    state.toggleFacilitySaved(facility.id);
    ecSnack(
      context,
      state.isFacilitySaved(facility.id)
          ? '${facility.name} saved.'
          : '${facility.name} removed from saved.',
    );
  }

  Future<void> _share() async {
    final profile = CareFacilityProfile.forFacility(
      facility,
      recordAt: _recordAt,
    );
    final text = <String>[
      facility.name,
      facility.address,
      if (facility.hasPhone) facility.phone,
      'Verified by ${profile.office}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ecSnack(context, 'Facility details copied. Share them with family.');
  }

  void _callFacility() {
    if (!facility.hasPhone) {
      ecSnack(context, 'No verified phone number is listed for this facility.');
      return;
    }
    ecSnack(context, 'Calling ${facility.name} · ${facility.phone} (sample).');
  }

  void _openDirections() {
    if (!facility.hasPlot) {
      ecSnack(context, 'Navigation unlocks after the LGU plots this facility.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareRouteScreen(facility: facility, route: _route),
      ),
    );
  }

  Future<void> _reportOutdated() async {
    final text = TextEditingController();
    var selected = 'Outdated hours or services';
    const reasons = <String>[
      'Outdated hours or services',
      'Wrong location or entrance',
      'Wrong contact number',
      'Other information',
    ];
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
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
                      Expanded(
                        child: Text(
                          'Report outdated info',
                          style: EcTheme.h3.copyWith(fontSize: 18),
                        ),
                      ),
                      EcPressable(
                        onTap: () => Navigator.of(sheetContext).pop(false),
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: EcColors.surface2,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: EcColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Your report goes to the Cabadbaran City Health Office. '
                    'It does not change the record automatically.',
                    style: EcTheme.small.copyWith(fontSize: 12.5, height: 1.45),
                  ),
                  const SizedBox(height: 10),
                  for (final reason in reasons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: EcPressable(
                        onTap: () => setSheet(() => selected = reason),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: selected == reason
                                ? EcColors.mint
                                : EcColors.surface2,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected == reason
                                  ? EcColors.emerald300
                                  : EcColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected == reason
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                size: 17,
                                color: selected == reason
                                    ? EcColors.emerald700
                                    : EcColors.mutedSoft,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  reason,
                                  style: EcTheme.smallStrong.copyWith(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 3),
                  TextField(
                    controller: text,
                    minLines: 2,
                    maxLines: 4,
                    style: EcTheme.small.copyWith(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'What should the LGU check? (optional)',
                      hintStyle: EcTheme.small.copyWith(
                        fontSize: 12.5,
                        color: EcColors.mutedSoft,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: EcSheenButton(
                      label: 'Send to City Health Office',
                      height: 46,
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    text.dispose();
    if (!mounted || sent != true) return;
    ecSnack(context, 'Report sent to the City Health Office. Thank you.');
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final saved = state.isFacilitySaved(facility.id);
    final profile = CareFacilityProfile.forFacility(
      facility,
      recordAt: _recordAt,
    );
    final open = facility.isOpenNow;
    final hasPlot = facility.hasPlot;

    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                EcScreenHeader(
                  leading: EcIconCircleButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  eyebrow: 'Facility record',
                  title: facility.name,
                  maxTitleLines: 2,
                  titleSize: 22,
                  subtitle: facility.verified
                      ? '${facility.kind.label} · ${facility.ownership.label} · LGU-verified'
                      : '${facility.kind.label} · ${facility.ownership.label}',
                  actions: [
                    EcIconCircleButton(
                      icon: saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      onTap: _toggleSave,
                    ),
                    EcIconCircleButton(
                      icon: Icons.ios_share_rounded,
                      onTap: _share,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _MapSection(
                  facility: facility,
                  profile: profile,
                  route: _route,
                  routeLoading: _routeLoading,
                  hasFix: _hasFix,
                  hasPlot: hasPlot,
                  puck: _puck,
                  controller: _mapController,
                  distanceLabel: _distanceLabel,
                  driveLabel: _driveLabel,
                  open: open,
                  onDirections: _openDirections,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.call_rounded,
                        label: 'Call',
                        onTap: _callFacility,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.navigation_rounded,
                        label: hasPlot ? 'Navigate' : 'Plot pending',
                        primary: true,
                        enabled: hasPlot,
                        onTap: _openDirections,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _QuickAction(
                        icon: saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        label: saved ? 'Saved' : 'Save',
                        saved: saved,
                        onTap: _toggleSave,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.share_rounded,
                        label: 'Share',
                        onTap: _share,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _VerificationCard(
                  facility: facility,
                  profile: profile,
                  hasPlot: hasPlot,
                ),
                if (!hasPlot) ...[
                  const SizedBox(height: 8),
                  const _PendingPlotBanner(),
                ],
                const SizedBox(height: 12),
                _LiveStatusCard(
                  facility: facility,
                  profile: profile,
                  open: open,
                ),
                const SizedBox(height: 18),
                ProfileSectionTitle(
                  eyebrow: 'Status',
                  title: open ? 'Open right now' : 'Closed right now',
                  subtitle:
                      'Hours, emergency access and verified desk details.',
                  trailing: _CountPill(open ? 'Open now' : 'Closed now'),
                ),
                const SizedBox(height: 8),
                _InfoPanel(
                  rows: [
                    (
                      Icons.schedule_rounded,
                      'Hours',
                      facility.open24
                          ? 'Open 24 hours · every day'
                          : facility.schedule,
                      facility.open24
                          ? 'No holiday closure reported'
                          : 'Hours maintained by the LGU',
                    ),
                    (
                      Icons.emergency_rounded,
                      facility.kind == FacilityKind.hospital
                          ? 'Emergency room'
                          : 'Walk-ins',
                      facility.kind == FacilityKind.hospital
                          ? (facility.open24
                                ? 'Open 24/7'
                                : 'During open hours')
                          : (open ? 'Accepted while open' : 'Call ahead'),
                      open ? 'Open now' : 'Closed now',
                    ),
                    (
                      Icons.call_rounded,
                      'Verified contact',
                      facility.hasPhone ? facility.phone : 'No phone listed',
                      'Confirmed by the LGU',
                    ),
                    (
                      Icons.groups_rounded,
                      'Field visit',
                      profile.fieldVisitLabel,
                      '${profile.office} · sample record',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ProfileSectionTitle(
                  eyebrow: 'Care capabilities',
                  title: 'What they can handle',
                  subtitle: 'Confirmed services for this record.',
                  trailing: _CountPill('${profile.services.length} listed'),
                ),
                const SizedBox(height: 8),
                _ServicesGrid(services: profile.services),
                const SizedBox(height: 18),
                ProfileSectionTitle(
                  eyebrow: 'Navigation layer',
                  title: 'Public information',
                  subtitle:
                      'Maintained by the LGU for navigation and care decisions.',
                ),
                const SizedBox(height: 8),
                _PublicInfoGrid(tiles: profile.publicInfo),
                const SizedBox(height: 18),
                ProfileSectionTitle(
                  eyebrow: 'Trust & audit',
                  title: 'Where this came from',
                  subtitle: 'The field evidence behind this published record.',
                  trailing: _CountPill(profile.recordVersion),
                ),
                const SizedBox(height: 8),
                _ProvenanceCard(profile: profile),
                const SizedBox(height: 12),
                _ReportCard(onReport: _reportOutdated),
                const SizedBox(height: 12),
                _EmergencyCard(onCall: () => showCall911Dialog(context)),
                const SizedBox(height: 10),
                Text(
                  'EmergenC supports 911 and never replaces it. For a '
                  'life-threatening emergency, call 911. This record is '
                  'maintained by the ${profile.office} and cached for offline use.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero and verification ──────────────────────────────────────────────────

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({
    required this.facility,
    required this.profile,
    required this.hasPlot,
  });

  final CareFacility facility;
  final CareFacilityProfile profile;
  final bool hasPlot;

  @override
  Widget build(BuildContext context) {
    final verified = facility.verified && hasPlot;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: verified
              ? const [Color(0xFFF3FDF6), Color(0xFFEAF9F0)]
              : const [Color(0xFFFFFAF0), Color(0xFFFEF3C7)],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: verified ? EcColors.emerald200 : EcColors.amberLine,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: verified ? EcColors.emerald100 : EcColors.amberLine,
              ),
            ),
            child: Icon(
              verified ? Icons.shield_rounded : Icons.location_off_rounded,
              size: 18,
              color: verified ? EcColors.emerald700 : EcColors.amber800,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verified
                      ? 'Verified by the LGU'
                      : hasPlot
                      ? 'Public listing · not field-verified'
                      : 'Location not verified yet',
                  style: EcTheme.smallStrong.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 1),
                Text(
                  verified
                      ? '${profile.fieldVisitLabel} · pin, services and contacts confirmed'
                      : hasPlot
                      ? 'The city has not completed a field visit for this listing.'
                      : 'Services and contacts are confirmed, but this facility has no verified map pin yet.',
                  style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: verified ? EcColors.emerald200 : EcColors.amberLine,
              ),
            ),
            child: Text(
              verified ? profile.publishedLabel.toUpperCase() : 'PENDING',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: .4,
                color: verified ? EcColors.emerald700 : EcColors.amber800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPlotBanner extends StatelessWidget {
  const _PendingPlotBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EA),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EcColors.amberLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 15,
            color: EcColors.amber800,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Coordinates pending LGU plotting',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                Text(
                  'This facility is not navigable yet. The LGU must plot and '
                  'verify the entrance before directions unlock.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Actions ────────────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.saved = false,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool saved;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final background = primary
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF052F1C), Color(0xFF0A5B2F)],
          )
        : null;
    final foreground = primary
        ? Colors.white
        : saved
        ? EcColors.emerald700
        : EcColors.ink2;
    return Opacity(
      opacity: enabled ? 1 : .58,
      child: EcPressable(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: background,
            color: background == null
                ? (saved ? EcColors.mint : Colors.white)
                : null,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: primary
                  ? Colors.transparent
                  : saved
                  ? EcColors.emerald200
                  : EcColors.border,
            ),
            boxShadow: EcShadows.soft,
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: primary ? EcColors.lime : foreground),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Map and route ──────────────────────────────────────────────────────────

class _MapSection extends StatelessWidget {
  const _MapSection({
    required this.facility,
    required this.profile,
    required this.route,
    required this.routeLoading,
    required this.hasFix,
    required this.hasPlot,
    required this.puck,
    required this.controller,
    required this.distanceLabel,
    required this.driveLabel,
    required this.open,
    required this.onDirections,
  });

  final CareFacility facility;
  final CareFacilityProfile profile;
  final CareRoutePath? route;
  final bool routeLoading;
  final bool hasFix;
  final bool hasPlot;
  final ValueNotifier<EcMapPuck?> puck;
  final EcMapboxController controller;
  final String distanceLabel;
  final String driveLabel;
  final bool open;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 205,
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: EcMapboxView(
                    center: EcMapLatLng(facility.lat, facility.lng),
                    zoom: 14.4,
                    radius: 0,
                    interactive: false,
                    fitRoute: true,
                    fitPadding: 40,
                    points: [
                      EcGeoPoint(
                        facility.lat,
                        facility.lng,
                        facility.kind.color,
                        icon: facility.kind.icon,
                        id: facility.id,
                        selected: hasPlot,
                      ),
                    ],
                    route: route?.points ?? const <EcGeoPoint>[],
                    puck: puck,
                    controller: controller,
                    fallback: const CustomPaint(
                      painter: _FacilityMapPainter(),
                      child: SizedBox.expand(),
                    ),
                  ),
                ),
                Positioned(
                  left: 9,
                  top: 9,
                  child: _MapChip(
                    icon: hasPlot
                        ? Icons.pin_drop_rounded
                        : Icons.warning_amber_rounded,
                    label: hasPlot ? 'LGU-plotted pin' : 'Pin not plotted yet',
                    warning: !hasPlot,
                  ),
                ),
                Positioned(
                  right: 9,
                  top: 9,
                  child: _MapChip(
                    icon: Icons.gps_fixed_rounded,
                    label: hasPlot ? '8 m accuracy' : 'Not verified',
                    muted: true,
                  ),
                ),
                if (routeLoading)
                  Positioned(
                    right: 9,
                    bottom: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .94),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: EcColors.hairline),
                        boxShadow: EcShadows.soft,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 9,
                            height: 9,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: EcColors.emerald600,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Updating route',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    _RouteMetric(value: distanceLabel, label: 'route'),
                    const SizedBox(width: 13),
                    _RouteMetric(value: driveLabel, label: 'drive'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: open ? EcColors.mint : EcColors.amberSoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: open
                                  ? EcColors.emerald700
                                  : EcColors.amber800,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            open ? 'Open now' : 'Closed now',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: open
                                  ? EcColors.emerald700
                                  : EcColors.amber800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Entrance: ',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: EcColors.ink2,
                        ),
                      ),
                      TextSpan(
                        text: profile.entranceLabel,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  !hasFix
                      ? 'Route distance starts when your GPS fix is available.'
                      : routeLoading
                      ? 'Recalculating the live Mapbox route from your current position.'
                      : route == null
                      ? 'Route unavailable right now — distance and drive time show a dash.'
                      : 'Live Mapbox route from your current position.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: EcPressable(
                        onTap: onDirections,
                        child: Container(
                          height: 33,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: EcColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.navigation_rounded,
                                size: 13,
                                color: EcColors.emerald700,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Route preview',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.tiny.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    EcPressable(
                      onTap: onDirections,
                      child: Text(
                        'Open directions  →',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapChip extends StatelessWidget {
  const _MapChip({
    required this.icon,
    required this.label,
    this.muted = false,
    this.warning = false,
  });

  final IconData icon;
  final String label;
  final bool muted;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: warning
            ? const Color(0xFFFFF8EA)
            : Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: warning ? EcColors.amberLine : EcColors.hairline,
        ),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 10,
            color: warning
                ? EcColors.amber800
                : muted
                ? EcColors.muted
                : EcColors.emerald700,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: warning ? FontWeight.w800 : FontWeight.w700,
              color: warning
                  ? EcColors.amber800
                  : muted
                  ? EcColors.muted
                  : EcColors.emerald800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteMetric extends StatelessWidget {
  const _RouteMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(
            fontSize: 16,
            color: value == '—' ? EcColors.mutedSoft : EcColors.ink,
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

// ── Live status ────────────────────────────────────────────────────────────

class _LiveStatusCard extends StatelessWidget {
  const _LiveStatusCard({
    required this.facility,
    required this.profile,
    required this.open,
  });

  final CareFacility facility;
  final CareFacilityProfile profile;
  final bool open;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF042416), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.lg),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: open ? EcColors.lime : EcColors.amber,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'LIVE ${facility.kind.label.toUpperCase()} STATUS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                    color: open ? EcColors.lime : EcColors.amber,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                profile.liveUpdatedLabel,
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: EcColors.heroMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            profile.liveTitle,
            style: EcTheme.h2.copyWith(
              fontSize: 22,
              color: Colors.white,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.liveNote,
            style: EcTheme.tiny.copyWith(
              fontSize: 11,
              height: 1.5,
              color: EcColors.heroMuted,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                for (var i = 0; i < profile.liveStats.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.liveStats[i].value,
                            style: EcTheme.number.copyWith(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            profile.liveStats[i].label,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              color: EcColors.heroMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.shield_rounded, size: 11, color: EcColors.lime),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Field-confirmed by the ${profile.office} · ${profile.fieldVisitLabel}',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.heroMuted,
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

// ── Sections ───────────────────────────────────────────────────────────────

class _CountPill extends StatelessWidget {
  const _CountPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.emerald200),
      ),
      child: Text(
        label,
        style: EcTheme.tiny.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: .4,
          color: EcColors.emerald700,
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid({required this.services});

  final List<CareServiceInfo> services;

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) return const SizedBox.shrink();
    final rest = services.skip(1).toList();
    return Column(
      children: [
        _ServiceTile(info: services.first),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 7),
          for (var i = 0; i < rest.length; i += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _ServiceCard(info: rest[i])),
                  const SizedBox(width: 7),
                  Expanded(
                    child: i + 1 < rest.length
                        ? _ServiceCard(info: rest[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
            if (i + 2 < rest.length) const SizedBox(height: 7),
          ],
        ],
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.info});

  final CareServiceInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 29,
                height: 29,
                decoration: BoxDecoration(
                  color: info.soft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(info.icon, size: 15, color: info.color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  info.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            info.detail,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              height: 1.4,
              color: EcColors.muted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            info.confirmed,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 9.5,
              color: EcColors.mutedSoft,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: info.state.soft,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: info.state.color.withValues(alpha: .18),
              ),
            ),
            child: Text(
              info.state.label.toUpperCase(),
              style: EcTheme.tiny.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .3,
                color: info.state.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.info});

  final CareServiceInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: info.soft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(info.icon, size: 18, color: info.color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 1),
                Text(
                  info.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.35),
                ),
                const SizedBox(height: 2),
                Text(
                  info.confirmed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: info.state.soft,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: info.state.color.withValues(alpha: .18),
              ),
            ),
            child: Text(
              info.state.label.toUpperCase(),
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: .3,
                color: info.state.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.rows});

  final List<(IconData, String, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(rows[i].$1, size: 15, color: EcColors.emerald700),
                const SizedBox(width: 8),
                SizedBox(
                  width: 74,
                  child: Text(
                    rows[i].$2,
                    style: EcTheme.tiny.copyWith(fontSize: 11),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rows[i].$3,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                      ),
                      Text(
                        rows[i].$4,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != rows.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1, color: EcColors.hairline),
              ),
          ],
        ],
      ),
    );
  }
}

class _PublicInfoGrid extends StatelessWidget {
  const _PublicInfoGrid({required this.tiles});

  final List<CareInfoTile> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 7) / 2;
        return Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: EcColors.surface2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(tile.icon, size: 11, color: EcColors.emerald700),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              tile.label.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .45,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tile.value,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 11,
                          height: 1.4,
                          color: EcColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ProvenanceCard extends StatelessWidget {
  const _ProvenanceCard({required this.profile});

  final CareFacilityProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        children: [
          for (var i = 0; i < profile.sources.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    shape: BoxShape.circle,
                    border: Border.all(color: EcColors.emerald200),
                  ),
                  child: Icon(
                    profile.sources[i].icon,
                    size: 12,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.sources[i].title,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                      ),
                      Text(
                        profile.sources[i].detail,
                        style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.4),
                      ),
                    ],
                  ),
                ),
                if (profile.sources[i].primary)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.lime,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'PRIMARY',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .3,
                        color: EcColors.emerald900,
                      ),
                    ),
                  ),
              ],
            ),
            if (i != profile.sources.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 7),
                child: Divider(height: 1, color: EcColors.hairline),
              ),
          ],
          const SizedBox(height: 4),
          const Divider(height: 1, color: EcColors.hairline),
          EcPressable(
            onTap: () => ecSnack(
              context,
              'The full version and audit history are available to LGU staff.',
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(
                    'View full audit trail',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: EcColors.emerald700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: EcColors.emerald700,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.onReport});

  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: EcColors.amberLine, style: BorderStyle.solid),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: EcColors.amberSoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.report_gmailerrorred_rounded,
              size: 16,
              color: EcColors.amber800,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'See something outdated?',
                  style: EcTheme.smallStrong.copyWith(fontSize: 13),
                ),
                Text(
                  'Send a correction to the City Health Office for review.',
                  style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          EcPressable(
            onTap: onReport,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: EcColors.amberLine),
              ),
              child: Text(
                'Report',
                style: EcTheme.tiny.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: EcColors.amber800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: EcColors.redSoft,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: EcColors.redLine),
      ),
      child: Row(
        children: [
          const Icon(Icons.emergency_rounded, size: 18, color: EcColors.red700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Life-threatening emergency? Call 911 instead of travelling.',
              style: EcTheme.tiny.copyWith(
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: EcColors.red700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          EcPressable(
            onTap: onCall,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: EcColors.sos,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'Call 911',
                style: EcTheme.tiny.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityMapPainter extends CustomPainter {
  const _FacilityMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2FAF4), Color(0xFFE2F3E8)],
        ).createShader(Offset.zero & size),
    );
    final block = Paint()..color = const Color(0xFFD7EEE0);
    for (final rect in <Rect>[
      Rect.fromLTWH(w * .06, h * .14, w * .24, h * .22),
      Rect.fromLTWH(w * .38, h * .10, w * .20, h * .18),
      Rect.fromLTWH(w * .66, h * .16, w * .24, h * .20),
      Rect.fromLTWH(w * .10, h * .52, w * .22, h * .22),
      Rect.fromLTWH(w * .42, h * .50, w * .24, h * .24),
      Rect.fromLTWH(w * .72, h * .56, w * .20, h * .20),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        block,
      );
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, h * .42),
      Offset(w, h * .42),
      road..strokeWidth = 9,
    );
    canvas.drawLine(
      Offset(w * .34, 0),
      Offset(w * .34, h),
      road..strokeWidth = 7,
    );
    canvas.drawLine(
      Offset(w * .68, 0),
      Offset(w * .68, h),
      road..strokeWidth = 6,
    );
    canvas.drawCircle(
      Offset(w * .52, h * .48),
      13,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * .52, h * .48),
      9,
      Paint()..color = EcColors.sos,
    );
  }

  @override
  bool shouldRepaint(covariant _FacilityMapPainter oldDelegate) => false;
}
