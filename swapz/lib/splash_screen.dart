import 'dart:async';

import 'package:flutter/material.dart';

import 'login_page.dart';
import 'splash_animation_view.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.animation, this.destination});

  final Widget? animation;
  final Widget? destination;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _splashTimer;
  bool _didNavigate = false;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 2600), _openLogin);
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  void _openLogin() {
    if (!mounted || _didNavigate) return;
    _didNavigate = true;
    _splashTimer?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => widget.destination ?? const LoginPage(),
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: GestureDetector(
          key: const ValueKey('splash-skip-area'),
          behavior: HitTestBehavior.opaque,
          onTap: _openLogin,
          child: widget.animation ?? SplashAnimationView(onSkip: _openLogin),
        ),
      ),
    );
  }
}
