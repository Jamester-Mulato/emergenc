import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'emergenc/emergenc_app.dart';
import 'emergenc/widgets/ec_mapbox.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  EcMapbox.configure();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Tahanan's exact full-screen mode.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  runApp(const EmergenCApp());
}
