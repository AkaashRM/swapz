import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SplashAnimationView extends StatefulWidget {
  const SplashAnimationView({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  State<SplashAnimationView> createState() => _SplashAnimationViewState();
}

class _SplashAnimationViewState extends State<SplashAnimationView> {
  late final WebViewController _controller;
  late final Future<void> _loadAnimation;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _loadAnimation = _load();
  }

  Future<void> _load() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.setBackgroundColor(const Color(0xFF2E1280));
    await _controller.addJavaScriptChannel(
      'SplashSkip',
      onMessageReceived: (_) => widget.onSkip?.call(),
    );
    final html = await rootBundle.loadString('web/spz_splash_animation.html.txt');
    final html = await rootBundle.loadString('web/splash_animation.html');
    await _controller.loadHtmlString(html);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loadAnimation,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ColoredBox(
            color: Color(0xFF2E1280),
            child: Center(
              child: Text(
                'Unable to load the splash animation.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const ColoredBox(color: Color(0xFF2E1280));
        }
        return WebViewWidget(controller: _controller);
      },
    );
  }
}
