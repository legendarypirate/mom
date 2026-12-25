import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_screen.dart';
import 'screens/offline_screen.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';
import 'widgets/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const EnkhekhApp());
}

class EnkhekhApp extends StatefulWidget {
  const EnkhekhApp({super.key, this.state});

  /// Only for tests. The app makes its own.
  final AppState? state;

  @override
  State<EnkhekhApp> createState() => _EnkhekhAppState();
}

class _EnkhekhAppState extends State<EnkhekhApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void initState() {
    super.initState();
    _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Эхчүүд',
          debugShowCheckedModeBanner: false,
          locale: const Locale('mn'),
          supportedLocales: const [Locale('mn')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: _state.colors.material(),
          home: !_state.ready
              ? const PageBackground(
                  child: Scaffold(backgroundColor: Colors.transparent, body: Center(child: CircularProgressIndicator())),
                )
              : _state.loggedIn
                  ? MomShell(state: _state)
                  : _state.loadErrorStatus != null
                      ? OfflineScreen(state: _state)
                      : LoginScreen(state: _state),
        );
      },
    );
  }
}
