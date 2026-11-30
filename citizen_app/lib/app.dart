import 'package:flutter/material.dart';

import 'citizen_shell.dart';
import 'design/ec_tokens.dart';

class EmergenCCitizenApp extends StatelessWidget {
  const EmergenCCitizenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EmergenC',
      debugShowCheckedModeBanner: false,
      theme: EcTheme.light,
      home: const CitizenShell(),
    );
  }
}
