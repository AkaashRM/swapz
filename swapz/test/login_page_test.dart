import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/login_page.dart';

void main() {
  const labels = [
    'Continue with Google',
    'Continue with Facebook',
    'Continue with Phone Number',
    'Continue with Email',
  ];

  List<Widget> options({VoidCallback? onTap}) => [
    for (final label in labels)
      OptionButton(
        leading: const Icon(Icons.login, color: kPurple),
        text: label,
        onTap: onTap ?? () {},
      ),
  ];

  testWidgets('provider icon buttons are accessible and fit in one row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: ProviderOptionsRow(options: options()),
            ),
          ),
        ),
      ),
    );

    final rects = <Rect>[];
    for (final label in labels) {
      final button = find.bySemanticsLabel(label);
      expect(button, findsOneWidget);
      rects.add(tester.getRect(button));
    }

    expect(rects.map((rect) => rect.width), everyElement(closeTo(56, 0.01)));
    expect(rects.map((rect) => rect.height), everyElement(closeTo(56, 0.01)));
    expect(rects.map((rect) => rect.top).toSet(), hasLength(1));
    final leftPositions = rects.map((rect) => rect.left).toList();
    final sortedLeftPositions = [...leftPositions]..sort();
    expect(leftPositions, orderedEquals(sortedLeftPositions));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'provider options wrap instead of overflowing on narrow screens',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 196,
                child: ProviderOptionsRow(options: options()),
              ),
            ),
          ),
        ),
      );

      final rects = labels
          .map((label) => tester.getRect(find.bySemanticsLabel(label)))
          .toList();

      expect(rects.map((rect) => rect.top).toSet().length, greaterThan(1));
      expect(tester.takeException(), isNull);
    },
  );
}
