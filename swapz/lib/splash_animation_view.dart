import 'package:flutter/widgets.dart';

import 'splash_animation_view_native.dart'
    if (dart.library.html) 'splash_animation_view_web.dart'
    as platform;

class SplashAnimationView extends StatelessWidget {
  const SplashAnimationView({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return platform.SplashAnimationView(onSkip: onSkip);
  }
}
