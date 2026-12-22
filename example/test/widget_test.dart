import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:styled_divider/styled_divider.dart';

void main() {
  /// Shows the gallery on a screen that is tall enough for all examples.
  Future<void> pumpGallery(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
  }

  testWidgets('shows every line style', (tester) async {
    await pumpGallery(tester);
    expect(tester.takeException(), isNull);

    final dividers = tester.widgetList<StyledDivider>(
      find.descendant(
        of: find.byType(LineStylesExample),
        matching: find.byType(StyledDivider),
      ),
    );
    expect(
      dividers.map((divider) => divider.lineStyle),
      DividerLineStyle.values,
    );
    for (final lineStyle in DividerLineStyle.values) {
      expect(find.text(lineStyle.name), findsAtLeast(1));
    }
  });

  testWidgets('the vertical dividers are as tall as the row', (tester) async {
    await pumpGallery(tester);
    final row = tester.getSize(
      find.descendant(
        of: find.byType(VerticalExample),
        matching: find.byType(IntrinsicHeight),
      ),
    );
    final dividers = find.byType(StyledVerticalDivider);
    expect(dividers, findsNWidgets(2));
    expect(tester.getSize(dividers.first), Size(16, row.height));
    expect(row.height, greaterThan(40));
  });

  testWidgets('the playground changes its divider', (tester) async {
    await pumpGallery(tester);
    StyledDivider divider() => tester.widget(
      find.descendant(
        of: find.byType(PlaygroundExample),
        matching: find.byType(StyledDivider),
      ),
    );
    expect(divider().lineStyle, DividerLineStyle.dashdotted);
    expect(divider().thickness, 4);

    await tester.tap(find.byType(DropdownButton<DividerLineStyle>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('dotted').last);
    await tester.pumpAndSettle();
    expect(divider().lineStyle, DividerLineStyle.dotted);

    await tester.tapAt(tester.getCenter(find.byType(Slider)));
    await tester.pumpAndSettle();
    expect(divider().thickness, 6);
  });
}
