// Layout in flex widgets and with extreme sizes: the dividers must never throw
// and must take the same space as Flutter's Divider and VerticalDivider.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/styled_divider.dart';

import 'test_utils.dart';

void main() {
  group('extreme sizes do not throw', () {
    final List<
      ({
        String name,
        double hostExtent,
        double? extent,
        double? thickness,
        double? indent,
        double? endIndent,
      })
    >
    cases =
        <
          ({
            String name,
            double hostExtent,
            double? extent,
            double? thickness,
            double? indent,
            double? endIndent,
          })
        >[
          (
            name: 'all zero',
            hostExtent: 200,
            extent: 0,
            thickness: 0,
            indent: 0,
            endIndent: 0,
          ),
          (
            name: 'thickness larger than extent',
            hostExtent: 200,
            extent: 0,
            thickness: 4,
            indent: null,
            endIndent: null,
          ),
          (
            name: 'much thicker than extent',
            hostExtent: 200,
            extent: 5,
            thickness: 12,
            indent: null,
            endIndent: null,
          ),
          (
            name: 'very small values',
            hostExtent: 200,
            extent: 0.5,
            thickness: 0.01,
            indent: 0.1,
            endIndent: 0.1,
          ),
          (
            name: 'indents larger than the line',
            hostExtent: 200,
            extent: null,
            thickness: 2,
            indent: 150,
            endIndent: 150,
          ),
          (
            name: 'zero host',
            hostExtent: 0,
            extent: null,
            thickness: 2,
            indent: null,
            endIndent: null,
          ),
          (
            name: 'one pixel host',
            hostExtent: 1,
            extent: 1,
            thickness: 1,
            indent: null,
            endIndent: null,
          ),
          (
            name: 'very thick',
            hostExtent: 10,
            extent: null,
            thickness: 1000,
            indent: null,
            endIndent: null,
          ),
          (
            name: 'long line',
            hostExtent: 100000,
            extent: null,
            thickness: 0,
            indent: null,
            endIndent: null,
          ),
        ];

    for (final ThemeData theme in <ThemeData>[m2Theme, m3Theme]) {
      for (final c in cases) {
        testWidgets('${c.name} (M${theme.useMaterial3 ? 3 : 2})', (
          WidgetTester tester,
        ) async {
          for (final DividerLineStyle style in DividerLineStyle.values) {
            await tester.pumpWidget(
              themed(
                theme: theme,
                Align(
                  alignment: Alignment.topLeft,
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: c.hostExtent,
                          child: StyledDivider(
                            height: c.extent,
                            thickness: c.thickness,
                            indent: c.indent,
                            endIndent: c.endIndent,
                            lineStyle: style,
                          ),
                        ),
                        SizedBox(
                          height: c.hostExtent,
                          child: StyledVerticalDivider(
                            width: c.extent,
                            thickness: c.thickness,
                            indent: c.indent,
                            endIndent: c.endIndent,
                            lineStyle: style,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: '$style');
            expect(
              tester.getSize(find.byType(StyledDivider)),
              Size(c.hostExtent, c.extent ?? 16),
              reason: '$style',
            );
            expect(
              tester.getSize(find.byType(StyledVerticalDivider)),
              Size(c.extent ?? 16, c.hostExtent),
              reason: '$style',
            );
          }
        });
      }
    }
  });

  group('in flex widgets', () {
    for (final DividerLineStyle style in DividerLineStyle.values) {
      testWidgets('$style StyledDivider in a Column fills the width', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          themed(
            Column(
              children: <Widget>[
                const SizedBox(height: 10),
                StyledDivider(lineStyle: style, indent: 8, endIndent: 8),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          dividerRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 10, 800, 16),
        );
        final Rect line = lineRect<StyledDivider>(tester);
        expect(line.left, 8);
        expect(line.right, 792);
      });

      testWidgets('$style StyledDivider in a Row behaves like Divider', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          themed(
            Center(
              child: Row(
                children: <Widget>[
                  const Divider(),
                  StyledDivider(lineStyle: style),
                  Expanded(child: StyledDivider(lineStyle: style)),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        // Unbounded width: zero wide, like Divider.
        expect(tester.getSize(find.byType(Divider)), const Size(0, 16));
        expect(
          tester.getSize(find.byType(StyledDivider).first),
          const Size(0, 16),
        );
        // Expanded: fills the rest of the row.
        expect(
          tester.getSize(find.byType(StyledDivider).last),
          const Size(800, 16),
        );
      });

      testWidgets('$style StyledVerticalDivider in a Row fills the height', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          themed(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                height: 50,
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 10),
                    StyledVerticalDivider(
                      lineStyle: style,
                      indent: 5,
                      endIndent: 5,
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          dividerRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(10, 0, 16, 50),
        );
        final Rect line = lineRect<StyledVerticalDivider>(tester);
        expect(line.top, 5);
        expect(line.bottom, 45);
      });

      testWidgets(
        '$style StyledVerticalDivider in a Column behaves like VerticalDivider',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            themed(
              Center(
                child: Column(
                  children: <Widget>[
                    const VerticalDivider(),
                    StyledVerticalDivider(lineStyle: style),
                    Expanded(child: StyledVerticalDivider(lineStyle: style)),
                  ],
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(VerticalDivider)),
            const Size(16, 0),
          );
          expect(
            tester.getSize(find.byType(StyledVerticalDivider).first),
            const Size(16, 0),
          );
          expect(
            tester.getSize(find.byType(StyledVerticalDivider).last),
            const Size(16, 600),
          );
        },
      );

      testWidgets('$style StyledVerticalDivider in an IntrinsicHeight row', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          themed(
            Align(
              alignment: Alignment.topLeft,
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 20, height: 40),
                    StyledVerticalDivider(lineStyle: style),
                    const SizedBox(width: 20, height: 30),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StyledVerticalDivider)),
          const Size(16, 40),
        );
      });

      testWidgets('$style StyledDivider in an IntrinsicWidth column', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          themed(
            Align(
              alignment: Alignment.topLeft,
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(width: 120, height: 20),
                    StyledDivider(lineStyle: style),
                    const SizedBox(width: 60, height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(StyledDivider)), const Size(120, 16));
      });

      testWidgets('$style dividers in lists', (WidgetTester tester) async {
        await tester.pumpWidget(
          themed(
            Column(
              children: <Widget>[
                Expanded(
                  child: ListView.separated(
                    itemCount: 30,
                    itemBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 20),
                    separatorBuilder: (BuildContext context, int index) =>
                        StyledDivider(lineStyle: style),
                  ),
                ),
                SizedBox(
                  height: 50,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 30,
                    itemBuilder: (BuildContext context, int index) =>
                        const SizedBox(width: 20),
                    separatorBuilder: (BuildContext context, int index) =>
                        StyledVerticalDivider(lineStyle: style),
                  ),
                ),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StyledDivider).first),
          const Size(800, 16),
        );
        expect(
          tester.getSize(find.byType(StyledVerticalDivider).first),
          const Size(16, 50),
        );
      });
    }
  });

  testWidgets('switching line styles', (WidgetTester tester) async {
    for (final DividerLineStyle style in <DividerLineStyle>[
      ...DividerLineStyle.values,
      ...DividerLineStyle.values.reversed,
    ]) {
      await tester.pumpWidget(
        themed(
          Column(
            children: <Widget>[
              StyledDivider(lineStyle: style, thickness: 2),
              Expanded(
                child: StyledVerticalDivider(lineStyle: style, thickness: 2),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
