import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/splash_screen.dart';

void main() {
  testWidgets('splash opens login after 2.6 seconds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          animation: SizedBox.shrink(),
          destination: SizedBox(key: ValueKey('login-target')),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('login-target')), findsNothing);

    await tester.pump(const Duration(milliseconds: 2599));
    expect(find.byKey(const ValueKey('login-target')), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('login-target')), findsOneWidget);
  });

  testWidgets('tapping splash skips the animation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          animation: SizedBox.shrink(),
          destination: SizedBox(key: ValueKey('login-target')),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const ValueKey('splash-skip-area')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('login-target')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('login-target')), findsOneWidget);
  });
}
