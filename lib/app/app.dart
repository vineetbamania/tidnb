import 'dart:async';

import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../presentation/home/home_screen.dart';
import '../presentation/logging/log_urge_sheet.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../state/tidnb_controller.dart';
import 'theme/tidnb_theme.dart';

class TidnbApp extends StatefulWidget {
  const TidnbApp({super.key, this.controller, this.enableWidgetDeepLinks});

  final TidnbController? controller;
  final bool? enableWidgetDeepLinks;

  @override
  State<TidnbApp> createState() => _TidnbAppState();
}

class _TidnbAppState extends State<TidnbApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final TidnbController _controller;
  late final bool _ownsController;
  StreamSubscription<Uri?>? _widgetClickSubscription;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TidnbController();
    if (_ownsController || _controller.isLoading) {
      _controller.initialize();
    }

    final shouldListen =
        widget.enableWidgetDeepLinks ?? (widget.controller == null);
    if (shouldListen) {
      _initHomeWidgetListener();
    }
  }

  Future<void> _initHomeWidgetListener() async {
    try {
      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (initialUri != null) {
        _handleWidgetUri(initialUri);
      }
      _widgetClickSubscription = HomeWidget.widgetClicked.listen(
        _handleWidgetUri,
      );
    } catch (_) {
      // Ignored in headless tests or unsupported platforms
    }
  }

  void _handleWidgetUri(Uri? uri) {
    if (uri == null) return;
    if (uri.scheme == 'tidnb' || uri.host == 'log_urge') {
      final navContext = _navigatorKey.currentContext;
      if (navContext != null && _controller.baseline != null) {
        showModalBottomSheet<void>(
          context: navContext,
          isScrollControlled: true,
          backgroundColor: TidnbColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          ),
          builder: (_) => LogUrgeSheet(controller: _controller),
        );
      }
    }
  }

  @override
  void dispose() {
    _widgetClickSubscription?.cancel();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'TIDNB',
      debugShowCheckedModeBanner: false,
      theme: TidnbTheme.darkTheme(),
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: TidnbColors.electricLime,
                ),
              ),
            );
          }

          if (_controller.baseline == null) {
            return OnboardingScreen(controller: _controller);
          }

          return HomeScreen(controller: _controller);
        },
      ),
    );
  }
}
