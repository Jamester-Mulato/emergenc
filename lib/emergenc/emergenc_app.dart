import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'citizen/citizen_shell.dart';
import 'citizen/care/care_data.dart';
import 'citizen/composition/app_manifest.dart';
import 'state/ec_app_state.dart';
import 'theme/ec_colors.dart';
import 'theme/ec_theme.dart';
import 'theme/ec_tokens.dart';
import 'widgets/ec_kit.dart';
import 'widgets/ec_lottie.dart';

class EmergenCApp extends StatefulWidget {
  const EmergenCApp({super.key});

  @override
  State<EmergenCApp> createState() => _EmergenCAppState();
}

class _EmergenCAppState extends State<EmergenCApp> {
  late final EcAppState _state = EcAppState();

  @override
  void initState() {
    super.initState();
    unawaited(ManifestStore.instance.load());
    unawaited(_loadCatalogue());
  }

  Future<void> _loadCatalogue() async {
    final live = await CareData.loadLive();
    if (live && mounted) setState(() {});
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EcScope(
      state: _state,
      child: MaterialApp(
        title: 'EmergenC',
        debugShowCheckedModeBanner: false,
        theme: EcTheme.light,
        themeMode: ThemeMode.light,
        scrollBehavior: const EcScrollBehavior(),
        home: const _BootGate(child: _EcRoot()),
      ),
    );
  }
}

/// A quiet Tahanan-style cold start: one mark, one name, one line, one loader.
class _BootGate extends StatefulWidget {
  const _BootGate({required this.child});

  final Widget child;

  @override
  State<_BootGate> createState() => _BootGateState();
}

class _BootGateState extends State<_BootGate> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: EcCurves.enter,
      switchOutCurve: EcCurves.exit,
      child: _ready
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : const _Splash(key: ValueKey('splash')),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const EcAmbient(),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 206,
                    height: 206,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const EcLottie('pulse', size: 206),
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            gradient: EcGradients.hero,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: EcShadows.greenGlow,
                          ),
                          child: const Icon(
                            Icons.health_and_safety_rounded,
                            size: 46,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'EmergenC',
                    style: EcTheme.display.copyWith(fontSize: 34),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Verified care. Clear directions.',
                    textAlign: TextAlign.center,
                    style: EcTheme.body.copyWith(
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '911 first. The right facility next.',
                    textAlign: TextAlign.center,
                    style: EcTheme.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Center(child: EcLottie('dots', size: 86)),
          ),
        ],
      ),
    );
  }
}

class _EcRoot extends StatelessWidget {
  const _EcRoot();

  @override
  Widget build(BuildContext context) {
    // The installed app is the medical EmergenC design. The LGU side is a
    // web-only workspace and is being rebuilt in Stage 2.
    if (!kIsWeb) return const CitizenShell();
    return const _LguRebuildPlaceholder();
  }
}

class _LguRebuildPlaceholder extends StatelessWidget {
  const _LguRebuildPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: const Center(
        child: Text(
          'LGU verification dashboard is being rebuilt.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
