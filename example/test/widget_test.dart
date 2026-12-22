import 'package:example/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/styled_divider.dart';

void main() {
  testWidgets('shows every line style horizontally and vertically', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(tester.takeException(), isNull);
    expect(find.text('StyledDivider Demo'), findsOneWidget);

    final List<StyledDivider> dividers = tester
        .widgetList<StyledDivider>(find.byType(StyledDivider))
        .toList();
    final List<StyledVerticalDivider> verticalDividers = tester
        .widgetList<StyledVerticalDivider>(find.byType(StyledVerticalDivider))
        .toList();
    expect(
      dividers.map((StyledDivider d) => d.lineStyle),
      DividerLineStyle.values,
    );
    expect(
      verticalDividers.map((StyledVerticalDivider d) => d.lineStyle),
      DividerLineStyle.values,
    );

    // The horizontal dividers span the screen and are 50 high.
    for (final Element divider in find.byType(StyledDivider).evaluate()) {
      expect(
        tester.getSize(find.byWidget(divider.widget)),
        const Size(800, 50),
      );
    }
    // The vertical dividers are 50 wide and fill the rest of the screen.
    final double appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    for (final Element divider
        in find.byType(StyledVerticalDivider).evaluate()) {
      final Rect rect = tester.getRect(find.byWidget(divider.widget));
      expect(rect.width, 50);
      expect(rect.bottom, 600);
      expect(rect.top, greaterThan(appBarBottom));
    }
  });
}
