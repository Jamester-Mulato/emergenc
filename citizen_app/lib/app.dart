import 'package:flutter/material.dart';

import 'data.dart';
import 'screens/assistance_screen.dart';
import 'screens/care_screen.dart';
import 'screens/cpr_screen.dart';
import 'screens/directions_screen.dart';
import 'screens/facility_screen.dart';
import 'screens/map_screen.dart';
import 'screens/programme_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/sos_screen.dart';
import 'screens/you_screen.dart';
import 'theme.dart';

class EcApp extends StatefulWidget {
  const EcApp({super.key});

  @override
  State<EcApp> createState() => _EcAppState();
}

class _EcAppState extends State<EcApp> {
  final _navKey = GlobalKey<NavigatorState>();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final tab = int.tryParse(Uri.base.queryParameters['tab'] ?? '');
    if (tab != null) _tab = tab.clamp(0, 3);
    final screen = Uri.base.queryParameters['screen'];
    if (screen != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        switch (screen) {
          case 'facility':
            _openFacility(EcData.careHero);
          case 'directions':
            _openDirections(EcData.careHero);
          case 'programme':
            _openProgramme(EcData.featuredProgramme);
          case 'saved':
            _openSaved();
          case 'sos':
            _openSos();
          case 'cpr':
            _push(CprScreen(onBack: () => Navigator.of(context).pop()));
        }
      });
    }
  }

  void _go(int index) => setState(() => _tab = index);

  Future<void> _push(Widget screen) {
    return _navKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _openFacility(Facility facility) {
    _push(
      FacilityScreen(
        facility: facility,
        onBack: () => Navigator.of(context).pop(),
        onOpenDirections: () => _openDirections(facility),
        onOpenSos: _openSos,
      ),
    );
  }

  void _openDirections(Facility facility) {
    _push(
      DirectionsScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenSos: _openSos,
      ),
    );
  }

  void _openProgramme(Programme programme) {
    _push(
      ProgrammeScreen(
        programme: programme,
        onBack: () => Navigator.of(context).pop(),
        onOpenSos: _openSos,
      ),
    );
  }

  void _openSaved() {
    _push(
      SavedScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenFacility: _openFacility,
        onOpenProgramme: _openProgramme,
        onOpenSos: _openSos,
      ),
    );
  }

  void _openSos() {
    _push(
      SosScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenCpr: () => _push(
          CprScreen(onBack: () => Navigator.of(context).pop()),
        ),
        onOpenDirections: () => _openDirections(EcData.careHero),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CareScreen(
        onNavigateTab: _go,
        onOpenFacility: _openFacility,
        onOpenDirections: _openDirections,
        onOpenAssistance: () => _go(2),
        onOpenProgramme: _openProgramme,
        onOpenSos: _openSos,
      ),
      MapScreen(
        onNavigateTab: _go,
        onOpenFacility: _openFacility,
        onOpenDirections: _openDirections,
        onOpenSos: _openSos,
      ),
      AssistanceScreen(
        onNavigateTab: _go,
        onOpenProgramme: _openProgramme,
        onOpenSos: _openSos,
      ),
      YouScreen(
        onNavigateTab: _go,
        onOpenSaved: _openSaved,
        onOpenSos: _openSos,
      ),
    ];
    return MaterialApp(
      title: 'EmergenC',
      debugShowCheckedModeBanner: false,
      theme: ecTheme(),
      builder: (context, child) {
        final size = MediaQuery.sizeOf(context);
        if (size.width <= 520) return child!;
        return ColoredBox(
          color: const Color(0xFFE7F6EC),
          child: Center(
            child: Container(
              width: 390,
              height: size.height,
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1F08170F),
                    blurRadius: 40,
                    offset: Offset(0, 0),
                  ),
                ],
              ),
              child: ClipRect(child: child),
            ),
          ),
        );
      },
      navigatorKey: _navKey,
      home: IndexedStack(index: _tab, children: pages),
    );
  }
}





