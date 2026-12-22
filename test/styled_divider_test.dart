import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/styled_divider.dart';

import 'test_utils.dart';

void main() {
  test('lineStyle defaults to solid', () {
    expect(const StyledDivider().lineStyle, DividerLineStyle.solid);
  });

  test('DividerLineStyle values', () {
    expect(DividerLineStyle.values, <DividerLineStyle>[
      DividerLineStyle.solid,
      DividerLineStyle.dotted,
      DividerLineStyle.dashed,
      DividerLineStyle.dashdotted,
    ]);
  });

  test('negative dimensions are rejected', () {
    double negative = -1;
    expect(() => StyledDivider(height: negative), throwsAssertionError);
    expect(() => StyledDivider(thickness: negative), throwsAssertionError);
    expect(() => StyledDivider(indent: negative), throwsAssertionError);
    expect(() => StyledDivider(endIndent: negative), throwsAssertionError);
  });

  group('Material 2 defaults', () {
    testWidgets('solid', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(const StyledDivider(), theme: m2Theme),
      );

      expect(
        dividerRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 0, 200, 16),
      );
      expect(
        lineRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 8, 200, 0),
      );
      expect(
        lineDecoration<StyledDivider>(tester),
        solidHorizontal(m2Theme.dividerColor, 0),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostHorizontal(StyledDivider(lineStyle: style), theme: m2Theme),
        );

        expect(
          dividerRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 0, 200, 16),
        );
        expect(
          lineRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 8, 200, 0),
        );
        expect(
          lineDecoration<StyledDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.bottom,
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
        hostHorizontal(const StyledDivider(), theme: m3Theme),
      );

      expect(
        dividerRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 0, 200, 16),
      );
      // Unlike Divider (1.0), a hairline in Material 3 too, in Divider's
      // Material 3 color.
      expect(
        lineRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 8, 200, 0),
      );
      expect(
        lineDecoration<StyledDivider>(tester),
        solidHorizontal(m3Theme.colorScheme.outlineVariant, 0),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostHorizontal(StyledDivider(lineStyle: style), theme: m3Theme),
        );

        expect(
          dividerRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 0, 200, 16),
        );
        expect(
          lineRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 8, 200, 0),
        );
        expect(
          lineDecoration<StyledDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.bottom,
            // ThemeData.dividerColor (ColorScheme.outline), unlike the solid
            // style and Divider (ColorScheme.outlineVariant).
            color: m3Theme.dividerColor,
            strokeWidth: 0,
            dash: unitDash[style]!,
          ),
        );
        expect(m3Theme.dividerColor, m3Theme.colorScheme.outline);
      });
    }
  });

  testWidgets('works without a MaterialApp or Theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            StyledDivider(),
            StyledDivider(lineStyle: DividerLineStyle.dashed),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(StyledDivider).first),
      const Size(800, 16),
    );
  });

  testWidgets('works without a Directionality (indent on the left)', (
    WidgetTester tester,
  ) async {
    for (final DividerLineStyle style in DividerLineStyle.values) {
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: StyledDivider(lineStyle: style, indent: 10, endIndent: 30),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final Rect rect = lineRect<StyledDivider>(tester);
      expect(rect.left, 10);
      expect(rect.right, 170);
    }
  });

  testWidgets('inside a MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              StyledDivider(),
              StyledDivider(lineStyle: DividerLineStyle.dotted),
            ],
          ),
        ),
      ),
    );
    final ThemeData theme = Theme.of(tester.element(find.byType(Column)));
    expect(
      tester.getSize(find.byType(StyledDivider).first),
      const Size(800, 16),
    );
    expect(
      tester
          .widget<DecoratedBox>(lineOf(find.byType(StyledDivider).first))
          .decoration,
      solidHorizontal(theme.colorScheme.outlineVariant, 0),
    );
    expect(
      tester
          .widget<DecoratedBox>(lineOf(find.byType(StyledDivider).last))
          .decoration,
      isDottedLine(
        linePosition: LinePosition.bottom,
        color: theme.dividerColor,
        strokeWidth: 0,
        dash: const <int>[1, 1],
      ),
    );
  });

  group('explicit values', () {
    testWidgets('solid height, thickness and color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(height: 30, thickness: 4, color: Colors.green),
        ),
      );

      expect(
        dividerRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 0, 200, 30),
      );
      expect(
        lineRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 13, 200, 4),
      );
      expect(
        lineDecoration<StyledDivider>(tester),
        solidHorizontal(Colors.green, 4),
      );
      expect(
        tester.renderObject(lineOf(find.byType(StyledDivider))),
        paints..path(color: Colors.green),
      );
    });

    for (final DividerLineStyle style in patternedStyles) {
      testWidgets('$style height, thickness and color', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(
              height: 30,
              thickness: 4,
              color: Colors.green,
              lineStyle: style,
            ),
          ),
        );

        expect(
          dividerRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 0, 200, 30),
        );
        // The box is half as thick as the line, and the line is stroked along
        // its bottom edge, so that the stroke is centered in the divider.
        expect(
          lineRect<StyledDivider>(tester),
          const Rect.fromLTWH(0, 13, 200, 2),
        );
        expect(
          lineDecoration<StyledDivider>(tester),
          isDottedLine(
            linePosition: LinePosition.bottom,
            color: Colors.green,
            strokeWidth: 4,
            dash: <int>[for (final int e in unitDash[style]!) e * 4],
          ),
        );

        final (:List<Dash> dashes, :Paint paint) = paintedDashes<StyledDivider>(
          tester,
        );
        expect(paint.color, isSameColorAs(Colors.green));
        expect(paint.strokeWidth, 4);
        expect(paint.style, PaintingStyle.stroke);
        // Every dash is on the center line of the divider (y = 2 in the
        // coordinates of the line's box, i.e. 15 in the divider).
        for (final Dash dash in dashes) {
          expect(dash.start.dy, 2);
        }
        expect(dashes.first.start.dx, 0);
      });
    }

    testWidgets('fractional thickness rounds the dash lengths', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(
            thickness: 1.5,
            lineStyle: DividerLineStyle.dashed,
          ),
        ),
      );
      expect(
        (lineDecoration<StyledDivider>(tester) as DottedDecoration).dash,
        <int>[8, 3],
      );
    });

    testWidgets('thin lines use a dash unit of at least 1', (
      WidgetTester tester,
    ) async {
      for (final double thickness in <double>[0, 0.2, 0.5, 1]) {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(
              thickness: thickness,
              lineStyle: DividerLineStyle.dashdotted,
            ),
          ),
        );
        expect(
          (lineDecoration<StyledDivider>(tester) as DottedDecoration).dash,
          <int>[3, 1, 1, 1],
        );
      }
    });
  });

  group('painted dash pattern', () {
    testWidgets('dashed', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(thickness: 2, lineStyle: DividerLineStyle.dashed),
          width: 100,
        ),
      );
      final List<Dash> dashes = paintedDashes<StyledDivider>(tester).dashes;
      // Dashes of 10 separated by gaps of 4; the last dash is cut at the end.
      expect(dashes.map((Dash d) => d.start.dx), <double>[
        0,
        14,
        28,
        42,
        56,
        70,
        84,
        98,
      ]);
      expect(dashes.map((Dash d) => d.length), <double>[
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        2,
      ]);
    });

    testWidgets('dotted', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(thickness: 3, lineStyle: DividerLineStyle.dotted),
          width: 20,
        ),
      );
      final List<Dash> dashes = paintedDashes<StyledDivider>(tester).dashes;
      expect(dashes.map((Dash d) => d.start.dx), <double>[0, 6, 12, 18]);
      expect(dashes.map((Dash d) => d.length), <double>[3, 3, 3, 2]);
    });

    testWidgets('dashdotted', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(
            thickness: 1,
            lineStyle: DividerLineStyle.dashdotted,
          ),
          width: 12,
        ),
      );
      final List<Dash> dashes = paintedDashes<StyledDivider>(tester).dashes;
      expect(dashes.map((Dash d) => d.start.dx), <double>[0, 4, 6, 10]);
      expect(dashes.map((Dash d) => d.length), <double>[3, 1, 3, 1]);
    });

    testWidgets('hairline', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(thickness: 0, lineStyle: DividerLineStyle.dotted),
          width: 10,
        ),
      );
      final (:List<Dash> dashes, :Paint paint) = paintedDashes<StyledDivider>(
        tester,
      );
      expect(paint.strokeWidth, 0);
      expect(dashes.map((Dash d) => d.start.dx), <double>[0, 2, 4, 6, 8]);
      expect(dashes.map((Dash d) => d.length), <double>[1, 1, 1, 1, 1]);
    });

    testWidgets('starts at the indent', (WidgetTester tester) async {
      await tester.pumpWidget(
        hostHorizontal(
          const StyledDivider(
            thickness: 2,
            indent: 30,
            endIndent: 20,
            lineStyle: DividerLineStyle.dashed,
          ),
          width: 100,
        ),
      );
      expect(
        lineRect<StyledDivider>(tester),
        const Rect.fromLTRB(30, 7, 80, 8),
      );
      final List<Dash> dashes = paintedDashes<StyledDivider>(tester).dashes;
      expect(dashes.map((Dash d) => d.start.dx), <double>[0, 14, 28, 42]);
      expect(dashes.map((Dash d) => d.length), <double>[10, 10, 10, 8]);
    });
  });

  group('indent and endIndent', () {
    for (final DividerLineStyle style in DividerLineStyle.values) {
      testWidgets('$style LTR', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(
              lineStyle: style,
              thickness: 2,
              indent: 10,
              endIndent: 30,
            ),
          ),
        );
        final Rect rect = lineRect<StyledDivider>(tester);
        expect(rect.left, 10);
        expect(rect.right, 170);
      });

      testWidgets('$style RTL', (WidgetTester tester) async {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(
              lineStyle: style,
              thickness: 2,
              indent: 10,
              endIndent: 30,
            ),
            textDirection: TextDirection.rtl,
          ),
        );
        // Like Divider, indent is on the leading (right) edge in RTL.
        final Rect rect = lineRect<StyledDivider>(tester);
        expect(rect.left, 30);
        expect(rect.right, 190);
      });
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
            hostHorizontal(
              StyledDivider(lineStyle: style),
              theme: base.copyWith(dividerTheme: dividerTheme),
            ),
          );
          expect(dividerRect<StyledDivider>(tester).height, 30);
          final Rect rect = lineRect<StyledDivider>(tester);
          expect(rect.left, 5);
          expect(rect.right, 193);
          final Decoration decoration = lineDecoration<StyledDivider>(tester);
          if (style == DividerLineStyle.solid) {
            expect(rect.top, 13.5);
            expect(rect.height, 3);
            expect(decoration, solidHorizontal(Colors.red, 3));
          } else {
            expect(rect.top, 13.5);
            expect(rect.height, 1.5);
            expect(
              decoration,
              isDottedLine(
                linePosition: LinePosition.bottom,
                color: Colors.red,
                strokeWidth: 3,
                dash: <int>[for (final int e in unitDash[style]!) e * 3],
              ),
            );
          }
        }
      });

      testWidgets('$m DividerTheme overrides ThemeData.dividerTheme', (
        WidgetTester tester,
      ) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            hostHorizontal(
              DividerTheme(
                data: const DividerThemeData(
                  space: 20,
                  color: Colors.blue,
                  indent: 1,
                ),
                child: StyledDivider(lineStyle: style, thickness: 2),
              ),
              theme: base.copyWith(dividerTheme: dividerTheme),
            ),
          );
          expect(dividerRect<StyledDivider>(tester).height, 20);
          final Rect rect = lineRect<StyledDivider>(tester);
          expect(rect.left, 1);
          // DividerTheme replaces (does not merge with) the ambient theme.
          expect(rect.right, 200);
          final Decoration decoration = lineDecoration<StyledDivider>(tester);
          if (style == DividerLineStyle.solid) {
            expect(decoration, solidHorizontal(Colors.blue, 2));
          } else {
            expect((decoration as DottedDecoration).color, Colors.blue);
          }
        }
      });

      testWidgets('$m widget values override the theme', (
        WidgetTester tester,
      ) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            hostHorizontal(
              StyledDivider(
                lineStyle: style,
                height: 10,
                thickness: 2,
                indent: 0,
                endIndent: 0,
                color: Colors.green,
              ),
              theme: base.copyWith(dividerTheme: dividerTheme),
            ),
          );
          expect(dividerRect<StyledDivider>(tester).height, 10);
          final Rect rect = lineRect<StyledDivider>(tester);
          expect(rect.left, 0);
          expect(rect.right, 200);
          expect(rect.top, 4);
          final Decoration decoration = lineDecoration<StyledDivider>(tester);
          if (style == DividerLineStyle.solid) {
            expect(decoration, solidHorizontal(Colors.green, 2));
          } else {
            expect((decoration as DottedDecoration).color, Colors.green);
            expect(decoration.strokeWidth, 2);
          }
        }
      });
    }

    testWidgets('M2 ThemeData.dividerColor is used by every style', (
      WidgetTester tester,
    ) async {
      for (final DividerLineStyle style in DividerLineStyle.values) {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(lineStyle: style),
            theme: ThemeData(useMaterial3: false, dividerColor: Colors.purple),
          ),
        );
        final Decoration decoration = lineDecoration<StyledDivider>(tester);
        if (style == DividerLineStyle.solid) {
          expect(decoration, solidHorizontal(Colors.purple, 0));
        } else {
          expect((decoration as DottedDecoration).color, Colors.purple);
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
            hostHorizontal(StyledDivider(lineStyle: style), theme: theme),
          );
          final Decoration decoration = lineDecoration<StyledDivider>(tester);
          if (style == DividerLineStyle.solid) {
            expect(
              decoration,
              solidHorizontal(theme.colorScheme.outlineVariant, 0),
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
        hostHorizontal(
          const StyledDivider(thickness: 4),
          theme: m3Theme.copyWith(
            dividerTheme: const DividerThemeData(
              radius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ),
      );
      expect(
        lineDecoration<StyledDivider>(tester),
        solidHorizontal(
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
        hostHorizontal(
          const StyledDivider(thickness: 0),
          theme: m3Theme.copyWith(
            dividerTheme: const DividerThemeData(
              radius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        lineDecoration<StyledDivider>(tester),
        solidHorizontal(m3Theme.colorScheme.outlineVariant, 0),
      );
    });

    testWidgets('DividerThemeData.radius is ignored by patterned styles', (
      WidgetTester tester,
    ) async {
      for (final DividerLineStyle style in patternedStyles) {
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(thickness: 4, lineStyle: style),
            theme: m3Theme.copyWith(
              dividerTheme: const DividerThemeData(
                radius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          (lineDecoration<StyledDivider>(
            tester,
          ) as DottedDecoration).borderRadius,
          isNull,
        );
      }
    });

    testWidgets('rebuilds when the theme changes', (WidgetTester tester) async {
      for (final DividerLineStyle style in DividerLineStyle.values) {
        await tester.pumpWidget(
          hostHorizontal(StyledDivider(lineStyle: style), theme: m2Theme),
        );
        await tester.pumpWidget(
          hostHorizontal(
            StyledDivider(lineStyle: style),
            theme: m2Theme.copyWith(
              dividerTheme: const DividerThemeData(
                color: Colors.orange,
                thickness: 2,
              ),
            ),
          ),
        );
        final Decoration decoration = lineDecoration<StyledDivider>(tester);
        if (style == DividerLineStyle.solid) {
          expect(decoration, solidHorizontal(Colors.orange, 2));
        } else {
          expect((decoration as DottedDecoration).color, Colors.orange);
        }
      }
    });
  });
}
