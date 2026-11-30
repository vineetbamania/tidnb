import 'dart:async';

import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/share_url_sanitizer.dart';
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

class _TidnbAppState extends State<TidnbApp> with WidgetsBindingObserver {
  static const MethodChannel _shareChannel = MethodChannel(
    'com.tidnb.tidnb/share_intent',
  );

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final TidnbController _controller;
  late final bool _ownsController;
  StreamSubscription<Uri?>? _widgetClickSubscription;

  Uri? _pendingWidgetUri;
  SharedUrlPayload? _pendingSharePayload;
  bool _isLogUrgeSheetOpen = false;
  int _sheetEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TidnbController();
    _controller.addListener(_onControllerChanged);

    if (_ownsController || _controller.isLoading) {
      _controller.initialize();
    }

    final shouldListen =
        widget.enableWidgetDeepLinks ?? (widget.controller == null);
    if (shouldListen) {
      _initHomeWidgetListener();
      _initShareIntentListener();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_controller.isLoading) {
      _controller.refreshFromStorage();
      final shouldListen =
          widget.enableWidgetDeepLinks ?? (widget.controller == null);
      if (shouldListen) {
        _consumePendingSharedText();
      }
    }
  }

  void _onControllerChanged() {
    if (_controller.isLoading || _controller.baseline == null) return;
    if (_pendingWidgetUri != null) {
      final uri = _pendingWidgetUri;
      _pendingWidgetUri = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleWidgetUri(uri);
      });
    }
    if (_pendingSharePayload != null) {
      final payload = _pendingSharePayload;
      _pendingSharePayload = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (payload != null) {
          _openLogUrgeSheet(
            initialTitle: payload.suggestedTitle,
            initialSourceUrl: payload.sanitizedUrl,
          );
        }
      });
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

  Future<void> _initShareIntentListener() async {
    try {
      _shareChannel.setMethodCallHandler((call) async {
        if (call.method == 'onSharedText') {
          _handleSharedText(call.arguments as String?);
        }
      });
      await _consumePendingSharedText();
    } catch (_) {
      // Ignored in headless tests or unsupported platforms
    }
  }

  Future<void> _consumePendingSharedText() async {
    try {
      final initialShared = await _shareChannel.invokeMethod<String>(
        'consumeInitialSharedText',
      );
      _handleSharedText(initialShared);
    } catch (_) {
      // Ignored in headless tests or unsupported platforms
    }
  }

  void _handleSharedText(String? rawText) {
    final payload = ShareUrlSanitizer.parseSharedText(rawText);
    if (payload == null) return;
    if (_controller.isLoading ||
        _controller.baseline == null ||
        _navigatorKey.currentContext == null) {
      _pendingSharePayload = payload;
      return;
    }
    _openLogUrgeSheet(
      initialTitle: payload.suggestedTitle,
      initialSourceUrl: payload.sanitizedUrl,
    );
  }

  void _handleWidgetUri(Uri? uri) {
    if (uri == null || uri.scheme != 'tidnb') return;
    if (uri.host == 'share') {
      _consumePendingSharedText();
      return;
    }
    if (uri.host == 'log_urge') {
      if (_controller.isLoading ||
          _controller.baseline == null ||
          _navigatorKey.currentContext == null) {
        _pendingWidgetUri = uri;
        return;
      }
      _openLogUrgeSheet();
    }
  }

  void _openLogUrgeSheet({String? initialTitle, String? initialSourceUrl}) {
    final navState = _navigatorKey.currentState;
    final navContext = _navigatorKey.currentContext;
    if (navState == null ||
        navContext == null ||
        _controller.baseline == null) {
      return;
    }
    if (_isLogUrgeSheetOpen && navState.canPop()) {
      navState.pop();
    }
    final epoch = ++_sheetEpoch;
    _isLogUrgeSheetOpen = true;
    showModalBottomSheet<void>(
      context: navContext,
      isScrollControlled: true,
      backgroundColor: TidnbColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (_) => LogUrgeSheet(
        controller: _controller,
        initialTitle: initialTitle,
        initialSourceUrl: initialSourceUrl,
      ),
    ).whenComplete(() {
      if (_sheetEpoch == epoch) {
        _isLogUrgeSheetOpen = false;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _widgetClickSubscription?.cancel();
    _controller.removeListener(_onControllerChanged);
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

          return HomeScreen(
            controller: _controller,
            onOpenLogUrge: _openLogUrgeSheet,
          );
        },
      ),
    );
  }
}
