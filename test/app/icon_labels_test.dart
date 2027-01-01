import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

/// An icon with no words beside it is silent to a screen reader unless it
/// carries a label. Every icon-only control on the home screen must have one.
void main() {
  testWidgets('each icon-only control announces what it does, in Arabic', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.byTooltip('الإعدادات'), findsOneWidget);
    expect(find.byTooltip('السجل'), findsOneWidget);
    expect(find.byTooltip('داكن'), findsOneWidget);

    for (final Element element in find.byType(IconButton).evaluate()) {
      final Widget widget = element.widget;
      expect(
        widget is IconButton && widget.tooltip != null,
        isTrue,
        reason: 'an icon button on the home screen has no label',
      );
    }
  });

  testWidgets('and in English once the language is switched', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('History'), findsOneWidget);
    expect(find.byTooltip('Dark'), findsOneWidget);
  });
}
