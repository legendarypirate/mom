import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../widgets/common.dart';

/// Shown at start when there is a saved login that could not be checked.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final noInternet = state.loadErrorStatus == 0;
    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: EnkhekhColors.paper,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: c.line),
                    ),
                    child: Icon(noInternet ? Icons.wifi_off_rounded : Icons.cloud_off_rounded, size: 46, color: c.strong),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      noInternet ? 'Интернэт холболт алга' : 'Сервертэй холбогдож чадсангүй',
                      textAlign: TextAlign.center,
                      style: nunito(22, 30, 800),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Холболтоо шалгаад дахин оролдоно уу. Таны бүртгэл хэвээр байгаа.',
                    textAlign: TextAlign.center,
                    style: nunito(16, 24, 600, EnkhekhColors.body),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Дахин оролдох',
                    icon: Icons.refresh_rounded,
                    busy: state.retrying,
                    onPressed: state.retry,
                  ),
                  const SizedBox(height: 16),
                  LinkButton(label: 'Гарах', onPressed: state.retrying ? null : state.logout),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
