import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/categories_data.dart';
import 'package:flutter_app/categories_page.dart';
import 'package:flutter_app/category_detail_screen.dart';

void main() {
  test('category sub-category counts match the category data', () {
    final counts = {
      for (final category in kCategories)
        category.id: category.subCategories.length,
    };

    expect(counts['electronics'], 8);
    expect(counts['vehicles'], 5);
    expect(counts['home-appliances'], 6);
    expect(counts['furniture'], 6);
    expect(counts['fashion'], 7);
    expect(counts['books-education'], 5);
    expect(counts['kids-baby'], 5);
    expect(counts['sports-fitness'], 4);
    expect(counts['home-kitchen'], 4);
    expect(counts['tools-industrial'], 4);
    expect(counts['collectibles-hobbies'], 4);
    expect(counts['pets'], 3);
  });

  testWidgets('category title opens its reusable detail screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CategoriesPage()));

    await tester.tap(find.text('Electronics').first);
    await tester.pumpAndSettle();

    expect(find.byType(CategoryDetailScreen), findsOneWidget);
    expect(find.text('Mobiles'), findsOneWidget);
  });

  testWidgets('category chevron expands its inline sub-categories', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CategoriesPage()));

    await tester.tap(find.byTooltip('Expand category').first);
    await tester.pumpAndSettle();

    expect(find.text('Mobiles'), findsOneWidget);
    expect(find.text('Gaming Consoles'), findsOneWidget);
  });
}
