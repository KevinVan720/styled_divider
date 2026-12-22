import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/styled_divider.dart';

import 'test_utils.dart';

void main() {
  test('lineStyle defaults to solid', () {
    expect(const StyledVerticalDivider().lineStyle, DividerLineStyle.solid);
  });

  test('negative dimensions are rejected', () {
    double negative = -1;
    expect(() => StyledVerticalDivider(width: negative), throwsAssertionError);
    expect(
      () => StyledVerticalDivider(thickness: negative),
      throwsAssertionError,
    );
    expect(() => StyledVerticalDivider(indent: negative), throwsAssertionError);
    expect(
      () => StyledVerticalDivider(endIndent: negative),
      throwsAssertionError,
    );
  });

  group('Material 2 defaults', () {
    testWidgets('solid', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostVertical(const StyledVerticalDivider(), theme: m2Theme),
      );

      expect(
        dividerRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(0, 0, 16, 100),
      );
      expect(
        lineRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(8, 0, 0, 100),
      );
      expect(
        lineDecoration<StyledVerticalDivider>(tester),
        solidVertical(m2Theme.dividerColor, 0),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostVertical(StyledVerticalDivider(lineStyle: style), theme: m2Theme),
        );

        expect(
          dividerRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(0, 0, 16, 100),
        );
        expect(
          lineRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(8, 0, 0, 100),
        );
        expect(
          lineDecoration<StyledVerticalDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.left,
            color: m2Theme.dividerColor,
            strokeWidth: 0,
            dash: unitDash[style]!,
          ),
        );
      });
    }
  });

  group('Material 3 defaults', () {
    testWidgets('solid', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostVertical(const StyledVerticalDivider(), theme: m3Theme),
      );

      expect(
        dividerRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(0, 0, 16, 100),
      );
      // Unlike VerticalDivider (1.0), a hairline in Material 3 too, in
      // VerticalDivider's Material 3 color.
      expect(
        lineRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(8, 0, 0, 100),
      );
      expect(
        lineDecoration<StyledVerticalDivider>(tester),
        solidVertical(m3Theme.colorScheme.outlineVariant, 0),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostVertical(StyledVerticalDivider(lineStyle: style), theme: m3Theme),
        );

        expect(
          dividerRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(0, 0, 16, 100),
        );
        expect(
          lineRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(8, 0, 0, 100),
        );
        expect(
          lineDecoration<StyledVerticalDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.left,
            // ThemeData.dividerColor (ColorScheme.outline), unlike the solid
            // style and VerticalDivider (ColorScheme.outlineVariant).
            color: m3Theme.dividerColor,
            strokeWidth: 0,
            dash: unitDash[style]!,
          ),
        );
      });
    }
  });

  testWidgets('works without a MaterialApp, Theme or Directionality', (
    WidgetTester tester,
  ) async {
    for (final DividerLineStyle style in DividerLineStyle.values) {
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 100,
            child: StyledVerticalDivider(
              lineStyle: style,
              indent: 10,
              endIndent: 30,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        dividerRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(0, 0, 16, 100),
      );
      final Rect rect = lineRect<StyledVerticalDivider>(tester);
      expect(rect.top, 10);
      expect(rect.bottom, 70);
    }
  });

  group('explicit values', () {
    testWidgets('solid width, thickness and color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        hostVertical(
          const StyledVerticalDivider(
            width: 30,
            thickness: 4,
            color: Colors.green,
          ),
        ),
      );

      expect(
        dividerRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(0, 0, 30, 100),
      );
      expect(
        lineRect<StyledVerticalDivider>(tester),
        const Rect.fromLTWH(13, 0, 4, 100),
      );
      expect(
        lineDecoration<StyledVerticalDivider>(tester),
        solidVertical(Colors.green, 4),
      );
      expect(
        tester.renderObject(lineOf(find.byType(StyledVerticalDivider))),
        paints..path(color: Colors.green),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style width, thickness and color', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          hostVertical(
            StyledVerticalDivider(
              width: 30,
              thickness: 4,
              color: Colors.green,
              lineStyle: style,
            ),
          ),
        );

        expect(
          dividerRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(0, 0, 30, 100),
        );
        expect(
          lineRect<StyledVerticalDivider>(tester),
          const Rect.fromLTWH(15, 0, 2, 100),
        );
        expect(
          lineDecoration<StyledVerticalDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.left,
            color: Colors.green,
            strokeWidth: 4,
            dash: <int>[for (final int e in unitDash[style]!) e * 4],
          ),
        );

        final (:List<Dash> dashes, :Paint paint) =
            paintedDashes<StyledVerticalDivider>(tester);
        expect(paint.color, isSameColorAs(Colors.green));
        expect(paint.strokeWidth, 4);
        expect(paint.style, PaintingStyle.stroke);
        for (final Dash dash in dashes) {
          expect(dash.start.dx, 0);
        }
        expect(dashes.first.start.dy, 0);
      });
    }
  });

  testWidgets('painted dash pattern', (WidgetTester tester) async {
    await tester.pumpWidget(
      hostVertical(
        const StyledVerticalDivider(
          thickness: 2,
          indent: 30,
          endIndent: 20,
          lineStyle: DividerLineStyle.dashed,
        ),
      ),
    );
    expect(
      lineRect<StyledVerticalDivider>(tester),
      const Rect.fromLTRB(8, 30, 9, 80),
    );
    final List<Dash> dashes = paintedDashes<StyledVerticalDivider>(tester)
        .dashes;
    expect(dashes.map((Dash d) => d.start.dy), <double>[0, 14, 28, 42]);
    expect(dashes.map((Dash d) => d.length), <double>[10, 10, 10, 8]);
  });

  group('indent and endIndent', () {
    for (final DividerLineStyle style in DividerLineStyle.values) {
      for (final TextDirection direction in TextDirection.values) {
        testWidgets('$style $direction', (WidgetTester tester) async {
          await tester.pumpWidget(
            hostVertical(
              StyledVerticalDivider(
                lineStyle: style,
                thickness: 2,
                indent: 10,
                endIndent: 30,
              ),
              textDirection: direction,
            ),
          );
          // The indent is always on top, whatever the text direction.
          final Rect rect = lineRect<StyledVerticalDivider>(tester);
          expect(rect.top, 10);
          expect(rect.bottom, 70);
        });
      }
    }
  });

  group('theme', () {
    const DividerThemeData dividerTheme = DividerThemeData(
      space: 30,
      thickness: 3,
      indent: 5,
      endIndent: 7,
      color: Colors.red,
    );

    for (final ThemeData base in <ThemeData>[m2Theme, m3Theme]) {
      final String m = base.useMaterial3 ? 'M3' : 'M2';

      testWidgets('$m ThemeData.dividerTheme is used by every style', (
        WidgetTester tester,
      ) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            hostVertical(
              StyledVerticalDivider(lineStyle: style),
              theme: base.copyWith(dividerTheme: dividerTheme),
            ),
          );
          expect(dividerRect<StyledVerticalDivider>(tester).width, 30);
          final Rect rect = lineRect<StyledVerticalDivider>(tester);
          expect(rect.top, 5);
          expect(rect.bottom, 93);
          final Decoration decoration = lineDecoration<StyledVerticalDivider>(
            tester,
          );
          if (style == DividerLineStyle.solid) {
            expect(rect.left, 13.5);
            expect(rect.width, 3);
            expect(decoration, solidVertical(Colors.red, 3));
          } else {
            expect(rect.left, 15);
            expect(rect.width, 1.5);
            expect(
              decoration,
              isDottedLine(
                linePosition: LinePosition.left,
                color: Colors.red,
                strokeWidth: 3,
                dash: <int>[for (final int e in unitDash[style]!) e * 3],
              ),
            );
          }
        }
      });

      testWidgets('$m widget values override the theme', (
        WidgetTester tester,
      ) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            hostVertical(
              StyledVerticalDivider(
                lineStyle: style,
                width: 10,
                thickness: 2,
                indent: 0,
                endIndent: 0,
                color: Colors.green,
              ),
              theme: base.copyWith(dividerTheme: dividerTheme),
            ),
          );
          expect(dividerRect<StyledVerticalDivider>(tester).width, 10);
          final Rect rect = lineRect<StyledVerticalDivider>(tester);
          expect(rect.top, 0);
          expect(rect.bottom, 100);
          final Decoration decoration = lineDecoration<StyledVerticalDivider>(
            tester,
          );
          if (style == DividerLineStyle.solid) {
            expect(decoration, solidVertical(Colors.green, 2));
          } else {
            expect((decoration as DottedDecoration).color, Colors.green);
            expect(decoration.strokeWidth, 2);
          }
        }
      });
    }

    testWidgets('DividerTheme widget is used', (WidgetTester tester) async {
      for (final DividerLineStyle style in DividerLineStyle.values) {
        await tester.pumpWidget(
          hostVertical(
            DividerTheme(
              data: dividerTheme,
              child: StyledVerticalDivider(lineStyle: style),
            ),
          ),
        );
        expect(dividerRect<StyledVerticalDivider>(tester).width, 30);
        final Rect rect = lineRect<StyledVerticalDivider>(tester);
        expect(rect.top, 5);
        expect(rect.bottom, 93);
        final Decoration decoration = lineDecoration<StyledVerticalDivider>(
          tester,
        );
        if (style == DividerLineStyle.solid) {
          expect(decoration, solidVertical(Colors.red, 3));
        } else {
          expect((decoration as DottedDecoration).color, Colors.red);
        }
      }
    });

    testWidgets(
      'M3: solid uses ColorScheme.outlineVariant, patterned styles use '
      'ThemeData.dividerColor',
      (WidgetTester tester) async {
        final ThemeData theme = ThemeData(
          useMaterial3: true,
          dividerColor: Colors.purple,
        );
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            hostVertical(StyledVerticalDivider(lineStyle: style), theme: theme),
          );
          final Decoration decoration = lineDecoration<StyledVerticalDivider>(
            tester,
          );
          if (style == DividerLineStyle.solid) {
            expect(
              decoration,
              solidVertical(theme.colorScheme.outlineVariant, 0),
            );
          } else {
            expect((decoration as DottedDecoration).color, Colors.purple);
          }
        }
      },
    );

    testWidgets('DividerThemeData.radius is used by the solid style', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        hostVertical(
          const StyledVerticalDivider(thickness: 4),
          theme: m3Theme.copyWith(
            dividerTheme: const DividerThemeData(
              radius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ),
      );
      expect(
        lineDecoration<StyledVerticalDivider>(tester),
        solidVertical(
          m3Theme.colorScheme.outlineVariant,
          4,
          radius: const BorderRadius.all(Radius.circular(2)),
        ),
      );
    });

    testWidgets('DividerThemeData.radius does not break hairlines', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        hostVertical(
          const StyledVerticalDivider(thickness: 0),
          theme: m3Theme.copyWith(
            dividerTheme: const DividerThemeData(
              radius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        lineDecoration<StyledVerticalDivider>(tester),
        solidVertical(m3Theme.colorScheme.outlineVariant, 0),
      );
    });
  });
}
