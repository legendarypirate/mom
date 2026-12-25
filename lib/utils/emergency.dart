import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/common.dart';

const emergencyNumber = '103';

/// Opens the phone's dialer with the number filled in. It does not call by
/// itself. When that fails the number is shown, on top of any open sheet.
Future<void> callEmergency(BuildContext context) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri(scheme: 'tel', path: emergencyNumber));
  } catch (_) {
    // No dialer on this device.
  }
  if (opened || !context.mounted) return;
  await showEnkhekhSheet<void>(
    context: context,
    title: '$emergencyNumber дугаарт залгана уу.',
    child: Builder(builder: (ctx) => SecondaryButton(label: 'Хаах', onPressed: () => Navigator.pop(ctx))),
  );
}
