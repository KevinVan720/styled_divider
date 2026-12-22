// Checks that the solid style looks exactly like Flutter's Divider and
// VerticalDivider given the same (effective) thickness, and that the other
// styles use the same layout and thickness. The defaults that intentionally
// differ from Flutter's in Material 3 (kept from 1.0.5) are checked at the end.

import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// The thickness StyledDivider uses: unlike Divider (1.0 in Material 3), it
/// defaults to 0.0 in Material 3 too. Divider is given this thickness
/// explicitly so that the rest of the parameters can be compared.
double _styledThickness(ThemeData theme, _Params p) {
  return p.thickness ?? theme.dividerTheme.thickness ?? 0.0;
}

/// The default color of the patterned styles: unlike Divider
/// (ColorScheme.outlineVariant in Material 3), they fall back to
/// ThemeData.dividerColor in Material 3 too.
Color _patternedColor(ThemeData theme, _Params p) {
  return p.color ?? theme.dividerTheme.color ?? theme.dividerColor;
}

/// Flutter's dividers assert when asked to draw a hairline (a thickness of 0)
/// with a border radius, so those combinations can't be compared.
bool _supportedByDivider(ThemeData theme, _Params p) {
  return theme.dividerTheme.radius == null || _styledThickness(theme, p) > 0;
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
                        thickness: _styledThickness(theme.value, p),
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
            final DottedDecoration decoration =
                tester.widget<DecoratedBox>(styledLine).decoration
                    as DottedDecoration;
            final BorderSide side = (expected.border! as Border).bottom;
            expect(
              decoration.color,
              _patternedColor(theme.value, p),
              reason: '$p $style',
            );
            if (!theme.value.useMaterial3) {
              expect(decoration.color, side.color, reason: '$p $style');
            }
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
                        thickness: _styledThickness(theme.value, p),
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
            final DottedDecoration decoration =
                tester.widget<DecoratedBox>(styledLine).decoration
                    as DottedDecoration;
            final BorderSide side = (expected.border! as Border).left;
            expect(
              decoration.color,
              _patternedColor(theme.value, p),
              reason: '$p $style',
            );
            if (!theme.value.useMaterial3) {
              expect(decoration.color, side.color, reason: '$p $style');
            }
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

  group('intentional Material 3 differences from Divider (1.0.5 defaults)', () {
    for (final ThemeData theme in <ThemeData>[
      m3Theme,
      ThemeData(useMaterial3: true, brightness: Brightness.dark),
      ThemeData(colorSchemeSeed: Colors.teal),
    ]) {
      final String name = '${theme.brightness} ${theme.colorScheme.primary}';

      testWidgets('StyledDivider ($name)', (WidgetTester tester) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            themed(
              theme: theme,
              Column(
                children: <Widget>[
                  const Divider(),
                  StyledDivider(lineStyle: style),
                ],
              ),
            ),
          );
          final BoxDecoration dividerDecoration =
              tester
                      .widget<DecoratedBox>(lineOf(find.byType(Divider)))
                      .decoration
                  as BoxDecoration;
          final BorderSide dividerSide =
              (dividerDecoration.border! as Border).bottom;
          expect(dividerSide.width, 1.0);
          expect(dividerSide.color, theme.colorScheme.outlineVariant);
          expect(
            tester.getSize(find.byType(StyledDivider)),
            tester.getSize(find.byType(Divider)),
          );
          final Decoration decoration = lineDecoration<StyledDivider>(tester);
          if (style == DividerLineStyle.solid) {
            // A hairline in Divider's color.
            expect(
              decoration,
              solidHorizontal(theme.colorScheme.outlineVariant, 0),
            );
          } else {
            // A hairline in ThemeData.dividerColor (ColorScheme.outline).
            final DottedDecoration dotted = decoration as DottedDecoration;
            expect(dotted.strokeWidth, 0);
            expect(dotted.color, theme.dividerColor);
            expect(dotted.color, theme.colorScheme.outline);
            expect(dotted.color, isNot(dividerSide.color));
          }
        }
      });

      testWidgets('StyledVerticalDivider ($name)', (WidgetTester tester) async {
        for (final DividerLineStyle style in DividerLineStyle.values) {
          await tester.pumpWidget(
            themed(
              theme: theme,
              Row(
                children: <Widget>[
                  const VerticalDivider(),
                  StyledVerticalDivider(lineStyle: style),
                ],
              ),
            ),
          );
          final BoxDecoration dividerDecoration =
              tester
                      .widget<DecoratedBox>(
                        lineOf(find.byType(VerticalDivider)),
                      )
                      .decoration
                  as BoxDecoration;
          final BorderSide dividerSide =
              (dividerDecoration.border! as Border).left;
          expect(dividerSide.width, 1.0);
          expect(dividerSide.color, theme.colorScheme.outlineVariant);
          expect(
            tester.getSize(find.byType(StyledVerticalDivider)),
            tester.getSize(find.byType(VerticalDivider)),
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
            final DottedDecoration dotted = decoration as DottedDecoration;
            expect(dotted.strokeWidth, 0);
            expect(dotted.color, theme.dividerColor);
            expect(dotted.color, theme.colorScheme.outline);
            expect(dotted.color, isNot(dividerSide.color));
          }
        }
      });
    }
  });
}
