import 'dart:async';
import 'dart:html' as html;
import 'dart:ui_web' as ui;

import 'package:flutter/widgets.dart';

class SplashAnimationView extends StatefulWidget {
  const SplashAnimationView({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  State<SplashAnimationView> createState() => _SplashAnimationViewState();
}

class _SplashAnimationViewState extends State<SplashAnimationView> {
  static const _viewType = 'spz-splash-animation';
  static bool _registered = false;
  late final StreamSubscription<html.MessageEvent> _messageSubscription;

  @override
  void initState() {
    super.initState();
    _messageSubscription = html.window.onMessage.listen((event) {
      if (event.data == 'spz-skip') widget.onSkip?.call();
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
          ..src = Uri.base.resolve('spz_splash_animation.html').toString()
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%';
      });
      _registered = true;
    }

    return const HtmlElementView(viewType: _viewType);
  }
}
