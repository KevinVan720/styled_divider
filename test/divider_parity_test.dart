// Checks that the solid style looks exactly like Flutter's Divider and
// VerticalDivider given the same arguments, and that the other styles use the
// same layout, thickness and color.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/src/dashed_line_decoration.dart';
import 'package:styled_divider/styled_divider.dart';

import 'test_utils.dart';

typedef _Params = ({
  double? extent,
  double? thickness,
  double? indent,
  double? endIndent,
  Color? color,
});

const List<_Params> _params = <_Params>[
  (extent: null, thickness: null, indent: null, endIndent: null, color: null),
  (extent: 24, thickness: 3, indent: 10, endIndent: 30, color: Colors.green),
  (extent: 0, thickness: 0, indent: 0, endIndent: 0, color: null),
  (extent: 5, thickness: 8, indent: 50, endIndent: null, color: null),
  (
    extent: null,
    thickness: 2.5,
    indent: null,
    endIndent: 7,
    color: Colors.amber,
  ),
];

final Map<String, ThemeData> _themes = <String, ThemeData>{
  'M2': m2Theme,
  'M3': m3Theme,
  'M2 dark': ThemeData(useMaterial3: false, brightness: Brightness.dark),
  'M3 dark': ThemeData(useMaterial3: true, brightness: Brightness.dark),
  'M2 dividerColor': ThemeData(
    useMaterial3: false,
    dividerColor: Colors.purple,
  ),
  'M3 dividerColor': ThemeData(useMaterial3: true, dividerColor: Colors.purple),
  'M3 seeded': ThemeData(colorSchemeSeed: Colors.teal),
  'M2 dividerTheme': m2Theme.copyWith(
    dividerTheme: const DividerThemeData(
      space: 12,
      thickness: 2,
      indent: 4,
      endIndent: 6,
      color: Colors.red,
    ),
  ),
  'M3 dividerTheme': m3Theme.copyWith(
    dividerTheme: const DividerThemeData(space: 40, thickness: 0.5, indent: 3),
  ),
  'M3 radius': m3Theme.copyWith(
    dividerTheme: const DividerThemeData(
      thickness: 4,
      radius: BorderRadius.all(Radius.circular(2)),
    ),
  ),
};

/// Flutter's dividers assert when asked to draw a hairline (a thickness of 0)
/// with a border radius, so those combinations can't be compared.
bool _supportedByDivider(ThemeData theme, _Params p) {
  final double thickness =
      p.thickness ??
      theme.dividerTheme.thickness ??
      (theme.useMaterial3 ? 1.0 : 0.0);
  return theme.dividerTheme.radius == null || thickness > 0;
}

void main() {
  for (final MapEntry<String, ThemeData> theme in _themes.entries) {
    for (final TextDirection direction in TextDirection.values) {
      testWidgets('StyledDivider matches Divider (${theme.key}, $direction)', (
        WidgetTester tester,
      ) async {
        for (final _Params p in _params.where(
          (_Params p) => _supportedByDivider(theme.value, p),
        )) {
          final Key dividerKey = UniqueKey();
          final Key styledKey = UniqueKey();
          await tester.pumpWidget(
            themed(
              theme: theme.value,
              textDirection: direction,
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 200,
                  child: Column(
                    children: <Widget>[
                      Divider(
                        key: dividerKey,
                        height: p.extent,
                        thickness: p.thickness,
                        indent: p.indent,
                        endIndent: p.endIndent,
                        color: p.color,
                      ),
                      StyledDivider(
                        key: styledKey,
                        height: p.extent,
                        thickness: p.thickness,
                        indent: p.indent,
                        endIndent: p.endIndent,
                        color: p.color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);

          final Rect dividerBox = tester.getRect(find.byKey(dividerKey));
          final Rect styledBox = tester.getRect(find.byKey(styledKey));
          expect(styledBox.size, dividerBox.size, reason: '$p');

          final Finder dividerLine = lineOf(find.byKey(dividerKey));
          final Finder styledLine = lineOf(find.byKey(styledKey));
          expect(
            tester.getRect(styledLine).shift(-styledBox.topLeft),
            tester.getRect(dividerLine).shift(-dividerBox.topLeft),
            reason: '$p',
          );
          final BoxDecoration expected =
              tester.widget<DecoratedBox>(dividerLine).decoration
                  as BoxDecoration;
          expect(
            tester.widget<DecoratedBox>(styledLine).decoration,
            expected,
            reason: '$p',
          );
          final Rect solidLine = tester
              .getRect(dividerLine)
              .shift(-dividerBox.topLeft);

          // The patterned styles use the same color and thickness, centered
          // on the same line.
          for (final DividerLineStyle style in patternedStyles) {
            await tester.pumpWidget(
              themed(
                theme: theme.value,
                textDirection: direction,
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 200,
                    child: Column(
                      children: <Widget>[
                        StyledDivider(
                          key: styledKey,
                          height: p.extent,
                          thickness: p.thickness,
                          indent: p.indent,
                          endIndent: p.endIndent,
                          color: p.color,
                          lineStyle: style,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
            final Rect patternedBox = tester.getRect(find.byKey(styledKey));
            expect(patternedBox.size, dividerBox.size, reason: '$p $style');
            final DashedLineDecoration decoration =
                tester.widget<DecoratedBox>(styledLine).decoration
                    as DashedLineDecoration;
            final BorderSide side = (expected.border! as Border).bottom;
            expect(decoration.color, side.color, reason: '$p $style');
            expect(decoration.strokeWidth, side.width, reason: '$p $style');
            final Rect dottedLine = tester
                .getRect(styledLine)
                .shift(-patternedBox.topLeft);
            expect(dottedLine.left, solidLine.left, reason: '$p $style');
            expect(dottedLine.right, solidLine.right, reason: '$p $style');
            // The patterned line is stroked along the bottom edge of its box,
            // so it covers the same rows as the solid line's border.
            expect(
              dottedLine.bottom,
              solidLine.bottom - side.width / 2,
              reason: '$p $style',
            );
          }
        }
      });
    }

    testWidgets(
      'StyledVerticalDivider matches VerticalDivider (${theme.key})',
      (WidgetTester tester) async {
        for (final _Params p in _params.where(
          (_Params p) => _supportedByDivider(theme.value, p),
        )) {
          final Key dividerKey = UniqueKey();
          final Key styledKey = UniqueKey();
          await tester.pumpWidget(
            themed(
              theme: theme.value,
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  height: 100,
                  child: Row(
                    children: <Widget>[
                      VerticalDivider(
                        key: dividerKey,
                        width: p.extent,
                        thickness: p.thickness,
                        indent: p.indent,
                        endIndent: p.endIndent,
                        color: p.color,
                      ),
                      StyledVerticalDivider(
                        key: styledKey,
                        width: p.extent,
                        thickness: p.thickness,
                        indent: p.indent,
                        endIndent: p.endIndent,
                        color: p.color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);

          final Rect dividerBox = tester.getRect(find.byKey(dividerKey));
          final Rect styledBox = tester.getRect(find.byKey(styledKey));
          expect(styledBox.size, dividerBox.size, reason: '$p');

          final Finder dividerLine = lineOf(find.byKey(dividerKey));
          final Finder styledLine = lineOf(find.byKey(styledKey));
          expect(
            tester.getRect(styledLine).shift(-styledBox.topLeft),
            tester.getRect(dividerLine).shift(-dividerBox.topLeft),
            reason: '$p',
          );
          final BoxDecoration expected =
              tester.widget<DecoratedBox>(dividerLine).decoration
                  as BoxDecoration;
          expect(
            tester.widget<DecoratedBox>(styledLine).decoration,
            expected,
            reason: '$p',
          );
          final Rect solidLine = tester
              .getRect(dividerLine)
              .shift(-dividerBox.topLeft);

          for (final DividerLineStyle style in patternedStyles) {
            await tester.pumpWidget(
              themed(
                theme: theme.value,
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    height: 100,
                    child: Row(
                      children: <Widget>[
                        StyledVerticalDivider(
                          key: styledKey,
                          width: p.extent,
                          thickness: p.thickness,
                          indent: p.indent,
                          endIndent: p.endIndent,
                          color: p.color,
                          lineStyle: style,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
            final Rect patternedBox = tester.getRect(find.byKey(styledKey));
            expect(patternedBox.size, dividerBox.size, reason: '$p $style');
            final DashedLineDecoration decoration =
                tester.widget<DecoratedBox>(styledLine).decoration
                    as DashedLineDecoration;
            final BorderSide side = (expected.border! as Border).left;
            expect(decoration.color, side.color, reason: '$p $style');
            expect(decoration.strokeWidth, side.width, reason: '$p $style');
            final Rect dottedLine = tester
                .getRect(styledLine)
                .shift(-patternedBox.topLeft);
            expect(dottedLine.top, solidLine.top, reason: '$p $style');
            expect(dottedLine.bottom, solidLine.bottom, reason: '$p $style');
            // The patterned line is stroked along the left edge of its box, so
            // it covers the same columns as the solid line's border.
            expect(
              dottedLine.left,
              solidLine.left + side.width / 2,
              reason: '$p $style',
            );
          }
        }
      },
    );
  }
}
