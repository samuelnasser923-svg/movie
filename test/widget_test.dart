import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/main.dart';

void main() {
  testWidgets('shows onboarding and opens the home screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MoviesApp());

    expect(find.text('Find Your Next\nFavorite Movie Here'), findsOneWidget);
    expect(find.text('Explore Now'), findsOneWidget);

    await tester.tap(find.text('Explore Now'));
    await tester.pumpAndSettle();

    expect(find.text('Watch Now'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('See More'), findsOneWidget);
  });
}
