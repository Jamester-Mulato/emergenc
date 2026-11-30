import 'dart:ui';

import 'package:flutter/material.dart';

import 'data/care_data.dart';
import 'design/ec_motion.dart';
import 'design/ec_tokens.dart';
import 'screens/alerts_screen.dart';
import 'screens/assistance_screen.dart';
import 'screens/care_screen.dart';
import 'screens/facility_screen.dart';
import 'screens/guidance_screen.dart';
import 'screens/map_screen.dart';
import 'screens/programme_screen.dart';
import 'screens/route_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/sos_screen.dart';
import 'screens/you_screen.dart';

class CitizenShell extends StatefulWidget {
  const CitizenShell({super.key});

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  final PageController _pages = PageController();
  final Set<String> _saved = <String>{'cdh', 'cho', 'malasakit'};
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index == _index) return;
    if (EcMotion.reduced(context)) {
      _pages.jumpToPage(index);
      setState(() => _index = index);
      return;
    }
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: EcCurves.enter,
    );
  }

  void _toggleSaved(String id) {
    setState(() {
      if (!_saved.add(id)) _saved.remove(id);
    });
  }

  Future<void> _openFacility(Facility facility) {
    return Navigator.of(context).push(
      EcPageRoute<void>(
        builder: (_) => FacilityScreen(
          facility: facility,
          saved: _saved.contains(facility.id),
          onToggleSaved: () => _toggleSaved(facility.id),
        ),
      ),
    );
  }

  Future<void> _openRoute(Facility facility) {
    return Navigator.of(context).push(
      EcPageRoute<void>(builder: (_) => RouteScreen(facility: facility)),
    );
  }

  Future<void> _openProgramme(Programme programme) {
    return Navigator.of(context).push(
      EcPageRoute<void>(builder: (_) => ProgrammeScreen(programme: programme)),
    );
  }

  Future<void> _openSos() async {
    await Navigator.of(context).push(
      EcPageRoute<void>(
        builder: (_) => SosScreen(
          onClose: () => Navigator.of(context).pop(),
          onOpenGuidance: (guidance) {
            Navigator.of(context).push(
              EcPageRoute<void>(
                builder: (_) => GuidanceScreen(guidance: guidance),
              ),
            );
          },
          onOpenRoute: _openRoute,
        ),
      ),
    );
  }

  Future<void> _openSaved() {
    return Navigator.of(context).push(
      EcPageRoute<void>(
        builder: (_) => SavedScreen(
          saved: _saved,
          onOpenFacility: _openFacility,
          onOpenProgramme: _openProgramme,
        ),
      ),
    );
  }

  Future<void> _openAlerts() {
    return Navigator.of(context).push(
      EcPageRoute<void>(builder: (_) => const AlertsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CareScreen(
        saved: _saved,
        onOpenFacility: _openFacility,
        onOpenRoute: _openRoute,
        onOpenProgramme: _openProgramme,
        onOpenAssistance: () => _go(2),
        onToggleSaved: _toggleSaved,
      ),
      MapScreen(
        onOpenFacility: _openFacility,
        onOpenRoute: _openRoute,
      ),
      AssistanceScreen(onOpenProgramme: _openProgramme),
      YouScreen(
        savedCount: _saved.length,
        onOpenSaved: _openSaved,
        onOpenAlerts: _openAlerts,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: PageView(
              controller: _pages,
              onPageChanged: (index) => setState(() => _index = index),
              children: pages,
            ),
          ),
          Positioned(
            right: 18,
            bottom: 88,
            child: _SosButton(onTap: _openSos),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: EcBottomNav(index: _index, onChanged: _go),
            ),
          ),
        ],
      ),
    );
  }
}

class _SosButton extends StatelessWidget {
  const _SosButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      semanticLabel: 'Open emergency guidance',
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          color: EcColors.red,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x59D92D20),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
            BoxShadow(
              color: Color(0x1FD92D20),
              blurRadius: 0,
              spreadRadius: 7,
            ),
          ],
        ),
        child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 23),
      ),
    );
  }
}

class EcBottomNav extends StatelessWidget {
  const EcBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.favorite_rounded, 'Care'),
    (Icons.map_rounded, 'Map'),
    (Icons.volunteer_activism_rounded, 'Assistance'),
    (Icons.person_rounded, 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 60,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xE6FFFFFF),
            border: Border.all(color: const Color(0xE6E1E9E3)),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F0B1F16),
                blurRadius: 30,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].$1,
                    label: _items[i].$2,
                    active: index == i,
                    onTap: () => onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? EcColors.emerald : const Color(0xFF7F9186);
    return Semantics(
      key: ValueKey('nav-$label'),
      selected: active,
      button: true,
      label: label,
      child: EcPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: EcCurves.enter,
          decoration: BoxDecoration(
            color: active ? EcColors.emeraldSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: EcTheme.smallStrong.copyWith(
                  fontSize: 8,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
