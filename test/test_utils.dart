import 'dart:ui' show PathMetric;

import 'package:dotted_decoration/dotted_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styled_divider/styled_divider.dart';

/// A Material 2 theme.
final ThemeData m2Theme = ThemeData(useMaterial3: false);

/// A Material 3 theme (the default since Flutter 3.16).
final ThemeData m3Theme = ThemeData(useMaterial3: true);

/// The line styles that are painted with a dash pattern.
const List<DividerLineStyle> patternedStyles = <DividerLineStyle>[
  DividerLineStyle.dotted,
  DividerLineStyle.dashed,
  DividerLineStyle.dashdotted,
];

/// The dash pattern (in multiples of the thickness) of each patterned style.
const Map<DividerLineStyle, List<int>> unitDash = <DividerLineStyle, List<int>>{
  DividerLineStyle.dotted: <int>[1, 1],
  DividerLineStyle.dashed: <int>[5, 2],
  DividerLineStyle.dashdotted: <int>[3, 1, 1, 1],
};

/// Wraps [child] in a [Theme] and a [Directionality], without a [MaterialApp].
Widget themed(
  Widget child, {
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return Theme(
    data: theme ?? m3Theme,
    child: Directionality(textDirection: textDirection, child: child),
  );
}

/// Places a horizontal divider in a box of the given [width] at the top left
/// corner of the screen, so that the divider's rect is `(0, 0, width, height)`.
Widget hostHorizontal(
  Widget divider, {
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  double width = 200,
}) {
  return themed(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: divider),
    ),
    theme: theme,
    textDirection: textDirection,
  );
}

/// Places a vertical divider in a box of the given [height] at the top left
/// corner of the screen, so that the divider's rect is `(0, 0, width, height)`.
Widget hostVertical(
  Widget divider, {
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  double height = 100,
}) {
  return themed(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(height: height, child: divider),
    ),
    theme: theme,
    textDirection: textDirection,
  );
}

/// Finds the [DecoratedBox] that paints the line of the divider found by
/// [divider].
Finder lineOf(Finder divider) {
  return find.descendant(of: divider, matching: find.byType(DecoratedBox));
}

/// The decoration used to paint the line of the only divider of type [T].
Decoration lineDecoration<T extends Widget>(WidgetTester tester) {
  return tester.widget<DecoratedBox>(lineOf(find.byType(T))).decoration;
}

/// The global rect of the box that paints the line of the only divider of
/// type [T].
Rect lineRect<T extends Widget>(WidgetTester tester) {
  return tester.getRect(lineOf(find.byType(T)));
}

/// The global rect of the only divider of type [T].
Rect dividerRect<T extends Widget>(WidgetTester tester) {
  return tester.getRect(find.byType(T));
}

/// The expected decoration of a solid horizontal line.
BoxDecoration solidHorizontal(
  Color color,
  double width, {
  BorderRadiusGeometry? radius,
}) {
  return BoxDecoration(
    borderRadius: radius,
    border: Border(bottom: BorderSide(color: color, width: width)),
  );
}

/// The expected decoration of a solid vertical line.
BoxDecoration solidVertical(
  Color color,
  double width, {
  BorderRadiusGeometry? radius,
}) {
  return BoxDecoration(
    borderRadius: radius,
    border: Border(left: BorderSide(color: color, width: width)),
  );
}

/// Matches a [DottedDecoration] that draws a single line.
Matcher isDottedLine({
  required LinePosition linePosition,
  required Color color,
  required double strokeWidth,
  required List<int> dash,
}) {
  return isA<DottedDecoration>()
      .having((DottedDecoration d) => d.shape, 'shape', Shape.line)
      .having(
        (DottedDecoration d) => d.linePosition,
        'linePosition',
        linePosition,
      )
      .having((DottedDecoration d) => d.color, 'color', color)
      .having((DottedDecoration d) => d.strokeWidth, 'strokeWidth', strokeWidth)
      .having((DottedDecoration d) => d.dash, 'dash', dash)
      .having((DottedDecoration d) => d.borderRadius, 'borderRadius', isNull);
}

/// A painted dash: where it starts (in the local coordinates of the line's
/// box) and how long it is.
typedef Dash = ({Offset start, double length});

/// Paints the line of the only divider of type [T] and returns the dashes of
/// the path it strokes, together with the paint used.
({List<Dash> dashes, Paint paint}) paintedDashes<T extends Widget>(
  WidgetTester tester,
) {
  Path? path;
  Paint? paint;
  expect(
    tester.renderObject(lineOf(find.byType(T))),
    paints
      ..something((Symbol method, List<dynamic> arguments) {
        if (method != #drawPath) {
          return false;
        }
        path = arguments[0] as Path;
        paint = arguments[1] as Paint;
        return true;
      }),
  );
  final List<Dash> dashes = <Dash>[
    for (final PathMetric metric in path!.computeMetrics())
      (
        start: metric.getTangentForOffset(0)!.position,
        length: metric.length,
      ),
  ];
  return (dashes: dashes, paint: paint!);
}
