import 'dart:async';
import 'dart:html' as html;
import 'dart:ui_web' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class SplashAnimationView extends StatefulWidget {
  const SplashAnimationView({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  State<SplashAnimationView> createState() => _SplashAnimationViewState();
}

class _SplashAnimationViewState extends State<SplashAnimationView> {
  static const _viewType = 'splash-animation';
  static bool _registered = false;
  static String? _animationMarkup;
  late final StreamSubscription<html.MessageEvent> _messageSubscription;
  late final Future<String> _loadAnimation;

  @override
  void initState() {
    super.initState();
    _loadAnimation = rootBundle.loadString('web/spz_splash_animation.html.txt');
    _messageSubscription = html.window.onMessage.listen((event) {
      if (event.data == 'splash-skip') widget.onSkip?.call();
    });
  }

  @override
  void dispose() {
    _messageSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_registered) {
      ui.platformViewRegistry.registerViewFactory(_viewType, (viewId) {
        return html.IFrameElement()
          ..srcdoc = _animationMarkup!
          ..src = Uri.base.resolve('splash_animation.html').toString()
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%';
      });
      _registered = true;
    }

    return FutureBuilder<String>(
      future: _loadAnimation,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ColoredBox(
            color: Color(0xFF2E1280),
            child: Center(
              child: Text(
                'Unable to load the splash animation.',
                style: TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const ColoredBox(color: Color(0xFF2E1280));
        }
        _animationMarkup = snapshot.data!;
        return const HtmlElementView(viewType: _viewType);
      },
    );
  }
}
