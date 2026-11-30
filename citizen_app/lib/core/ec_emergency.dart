import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/ec_tokens.dart';

/// The only emergency call path. EmergenC never receives the call, dispatches
/// anyone, or tracks a response.
Future<void> confirmAndCall911(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.call_rounded, color: EcColors.red),
      title: const Text('Call 911?'),
      content: const Text(
        'This opens your phone dialer for 911. If the dialer does not open, '
        'dial 911 manually. EmergenC does not place or receive the call.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: EcColors.red),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Call 911'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  final opened = await launchUrl(Uri.parse('tel:911'));
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Could not open the dialer. Dial 911 manually.',
          style: EcTheme.small.copyWith(color: Colors.white),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: EcColors.forest,
      ),
    );
  }
}
