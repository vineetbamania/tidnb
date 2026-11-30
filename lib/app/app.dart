import 'package:material_ui/material_ui.dart';

import '../presentation/home/home_screen.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../state/tidnb_controller.dart';
import 'theme/tidnb_theme.dart';

class TidnbApp extends StatefulWidget {
  const TidnbApp({super.key, this.controller});

  final TidnbController? controller;

  @override
  State<TidnbApp> createState() => _TidnbAppState();
}

class _TidnbAppState extends State<TidnbApp> {
  late final TidnbController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TidnbController();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
