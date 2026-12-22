import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'dashed_line_decoration.dart';
import 'divider_line_style.dart';

/// A thin horizontal line drawn in a [DividerLineStyle], with padding on
/// either side.
///
/// This widget takes the same arguments as Flutter's [Divider], plus
/// [lineStyle] and [dashPattern]. The other styles use the same size and
/// thickness as [DividerLineStyle.solid] (the default), but draw the line as
/// dots or dashes.
///
/// The box's total height is controlled by [height]. The line is centered
/// vertically within it.
///
/// Arguments that are null fall back to the ambient [DividerThemeData] (see
/// [DividerTheme] and [ThemeData.dividerTheme]), and then to the same defaults
/// as [Divider]. A solid [StyledDivider] looks exactly like a [Divider] with the
/// same arguments.
///
/// ```dart
/// const StyledDivider(
///   color: Colors.green,
///   height: 50,
///   thickness: 2,
///   indent: 20,
///   endIndent: 20,
///   lineStyle: DividerLineStyle.dotted,
/// )
/// ```
///
/// See also:
///
///  * [StyledVerticalDivider], the vertical analog of this widget.
///  * [Divider], the Material Design divider this widget is modeled on.
class StyledDivider extends StatelessWidget {
  /// Creates a horizontal divider drawn in the given [lineStyle].
  ///
  /// The [height], [thickness], [indent], and [endIndent] must be null or
  /// non-negative.
  const StyledDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.lineStyle = DividerLineStyle.solid,
    this.dashPattern,
  }) : assert(height == null || height >= 0.0),
       assert(thickness == null || thickness >= 0.0),
       assert(indent == null || indent >= 0.0),
       assert(endIndent == null || endIndent >= 0.0);

  /// The divider's height extent.
  ///
  /// The line itself is always drawn as a horizontal line that is centered
  /// within the height specified by this value.
  ///
  /// If this is null, then [DividerThemeData.space] is used. If that is also
  /// null, then this defaults to 16.0.
  final double? height;

  /// The thickness of the line drawn within the divider.
  ///
  /// A divider with a [thickness] of 0.0 is always drawn as a line with a
  /// height of exactly one device pixel.
  ///
  /// The dashes and gaps of the dotted, dashed and dash-dotted styles scale
  /// with the thickness (see [DividerLineStyle]).
  ///
  /// If this is null, then [DividerThemeData.thickness] is used. If that is
  /// also null, then this defaults to 1.0 when [ThemeData.useMaterial3] is
  /// true, and to 0.0 otherwise, like [Divider].
  final double? thickness;

  /// The amount of empty space to the leading edge of the divider (the left
  /// edge in left-to-right text, the right edge in right-to-left text).
  ///
  /// If this is null, then [DividerThemeData.indent] is used. If that is also
  /// null, then this defaults to 0.0.
  final double? indent;

  /// The amount of empty space to the trailing edge of the divider (the right
  /// edge in left-to-right text, the left edge in right-to-left text).
  ///
  /// If this is null, then [DividerThemeData.endIndent] is used. If that is
  /// also null, then this defaults to 0.0.
  final double? endIndent;

  /// The color to use when painting the line.
  ///
  /// If this is null, then [DividerThemeData.color] is used. If that is also
  /// null, then this defaults to [ColorScheme.outlineVariant] when
  /// [ThemeData.useMaterial3] is true, and to [ThemeData.dividerColor]
  /// otherwise, like [Divider].
  final Color? color;

  /// The pattern used to draw the line.
  ///
  /// Defaults to [DividerLineStyle.solid]. Use [dashPattern] for other patterns.
  final DividerLineStyle lineStyle;

  /// The lengths of the dashes and gaps of a custom pattern, in logical pixels.
  ///
  /// The first value is the length of a dash, the second one the length of the
  /// gap after it, and so on. The pattern starts at the left end of the line and
  /// is repeated until the other end. For example, `[8, 4]` draws dashes of 8
  /// pixels with gaps of 4 pixels, and `[8]` uses the same length for both.
  ///
  /// The lengths must not be negative, and at least one of them must be larger
  /// than zero. Unlike the patterns of a [DividerLineStyle], they do not scale
  /// with the [thickness].
  ///
  /// If this is not null, [lineStyle] is not used.
  final List<double>? dashPattern;

  @override
  Widget build(BuildContext context) {
    return _buildDivider(
      context,
      axis: Axis.horizontal,
      extent: height,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: color,
      lineStyle: lineStyle,
      dashPattern: dashPattern,
    );
  }
}

/// A thin vertical line drawn in a [DividerLineStyle], with padding on either
/// side.
///
/// This widget takes the same arguments as Flutter's [VerticalDivider], plus
/// [lineStyle] and [dashPattern]. The other styles use the same size and
/// thickness as [DividerLineStyle.solid] (the default), but draw the line as
/// dots or dashes.
///
/// The box's total width is controlled by [width]. The line is centered
/// horizontally within it.
///
/// Arguments that are null fall back to the ambient [DividerThemeData] (see
/// [DividerTheme] and [ThemeData.dividerTheme]), and then to the same defaults
/// as [VerticalDivider]. A solid [StyledVerticalDivider] looks exactly like a
/// [VerticalDivider] with the same arguments.
///
/// ```dart
/// const StyledVerticalDivider(
///   color: Colors.green,
///   width: 50,
///   thickness: 2,
///   indent: 20,
///   endIndent: 20,
///   lineStyle: DividerLineStyle.dotted,
/// )
/// ```
///
/// See also:
///
///  * [StyledDivider], the horizontal analog of this widget.
///  * [VerticalDivider], the Material Design divider this widget is modeled
///    on.
class StyledVerticalDivider extends StatelessWidget {
  /// Creates a vertical divider drawn in the given [lineStyle].
  ///
  /// The [width], [thickness], [indent], and [endIndent] must be null or
  /// non-negative.
  const StyledVerticalDivider({
    super.key,
    this.width,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.lineStyle = DividerLineStyle.solid,
    this.dashPattern,
  }) : assert(width == null || width >= 0.0),
       assert(thickness == null || thickness >= 0.0),
       assert(indent == null || indent >= 0.0),
       assert(endIndent == null || endIndent >= 0.0);

  /// The divider's width.
  ///
  /// The line itself is always drawn as a vertical line that is centered
  /// within the width specified by this value.
  ///
  /// If this is null, then [DividerThemeData.space] is used. If that is also
  /// null, then this defaults to 16.0.
  final double? width;

  /// The thickness of the line drawn within the divider.
  ///
  /// A divider with a [thickness] of 0.0 is always drawn as a line with a
  /// width of exactly one device pixel.
  ///
  /// The dashes and gaps of the dotted, dashed and dash-dotted styles scale
  /// with the thickness (see [DividerLineStyle]).
  ///
  /// If this is null, then [DividerThemeData.thickness] is used. If that is
  /// also null, then this defaults to 1.0 when [ThemeData.useMaterial3] is
  /// true, and to 0.0 otherwise, like [VerticalDivider].
  final double? thickness;

  /// The amount of empty space on top of the divider.
  ///
  /// If this is null, then [DividerThemeData.indent] is used. If that is also
  /// null, then this defaults to 0.0.
  final double? indent;

  /// The amount of empty space under the divider.
  ///
  /// If this is null, then [DividerThemeData.endIndent] is used. If that is
  /// also null, then this defaults to 0.0.
  final double? endIndent;

  /// The color to use when painting the line.
  ///
  /// If this is null, then [DividerThemeData.color] is used. If that is also
  /// null, then this defaults to [ColorScheme.outlineVariant] when
  /// [ThemeData.useMaterial3] is true, and to [ThemeData.dividerColor]
  /// otherwise, like [VerticalDivider].
  final Color? color;

  /// The pattern used to draw the line.
  ///
  /// Defaults to [DividerLineStyle.solid]. Use [dashPattern] for other patterns.
  final DividerLineStyle lineStyle;

  /// The lengths of the dashes and gaps of a custom pattern, in logical pixels.
  ///
  /// The first value is the length of a dash, the second one the length of the
  /// gap after it, and so on. The pattern starts at the top end of the line and
  /// is repeated until the other end. For example, `[8, 4]` draws dashes of 8
  /// pixels with gaps of 4 pixels, and `[8]` uses the same length for both.
  ///
  /// The lengths must not be negative, and at least one of them must be larger
  /// than zero. Unlike the patterns of a [DividerLineStyle], they do not scale
  /// with the [thickness].
  ///
  /// If this is not null, [lineStyle] is not used.
  final List<double>? dashPattern;

  @override
  Widget build(BuildContext context) {
    return _buildDivider(
      context,
      axis: Axis.vertical,
      extent: width,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: color,
      lineStyle: lineStyle,
      dashPattern: dashPattern,
    );
  }
}

/// Builds a divider along [axis], resolving the null arguments against the
/// ambient [DividerThemeData] and the defaults documented on [StyledDivider].
Widget _buildDivider(
  BuildContext context, {
  required Axis axis,
  required double? extent,
  required double? thickness,
  required double? indent,
  required double? endIndent,
  required Color? color,
  required DividerLineStyle lineStyle,
  required List<double>? dashPattern,
}) {
  assert(
    dashPattern == null || DashedLineDecoration.isValidPattern(dashPattern),
    'The lengths of the dashPattern must not be negative, and at least one of '
    'them must be larger than zero: $dashPattern',
  );
  final DividerThemeData dividerTheme = DividerTheme.of(context);
  final double effectiveExtent = extent ?? dividerTheme.space ?? 16.0;
  final double effectiveThickness =
      thickness ??
      dividerTheme.thickness ??
      (Theme.of(context).useMaterial3 ? 1.0 : 0.0);
  final double effectiveIndent = indent ?? dividerTheme.indent ?? 0.0;
  final double effectiveEndIndent = endIndent ?? dividerTheme.endIndent ?? 0.0;
  // This resolves the color exactly like Divider: color, then
  // DividerThemeData.color, then the Material 2 or Material 3 default.
  final BorderSide side = Divider.createBorderSide(
    context,
    color: color,
    width: effectiveThickness,
  );
  // Without an ambient Directionality, indent is on the left, as it always was
  // before this widget supported right-to-left text.
  final TextDirection textDirection =
      Directionality.maybeOf(context) ?? TextDirection.ltr;

  final bool horizontal = axis == Axis.horizontal;
  final EdgeInsets indents = horizontal
      ? EdgeInsetsDirectional.only(
          start: effectiveIndent,
          end: effectiveEndIndent,
        ).resolve(textDirection)
      : EdgeInsets.only(top: effectiveIndent, bottom: effectiveEndIndent);

  final Widget line;
  if (dashPattern == null && lineStyle == DividerLineStyle.solid) {
    line = Container(
      width: horizontal ? null : effectiveThickness,
      height: horizontal ? effectiveThickness : null,
      margin: indents,
      decoration: BoxDecoration(
        // Like Divider, but a hairline (thickness 0) can't be drawn with a
        // border radius, so the radius is only used for thicker lines.
        borderRadius: effectiveThickness > 0
            ? dividerTheme.radius?.resolve(textDirection)
            : null,
        border: horizontal ? Border(bottom: side) : Border(left: side),
      ),
    );
  } else {
    // DashedLineDecoration strokes the line along one edge of its box, and the
    // stroke is centered on that edge. To center the line in the divider like
    // the solid style, the box is half as thick as the line and is followed by
    // a margin of the other half, so that the stroked edge is the center line.
    final double half = effectiveThickness / 2;
    line = Container(
      width: horizontal ? null : half,
      height: horizontal ? half : null,
      margin:
          indents +
          (horizontal
              ? EdgeInsets.only(bottom: half)
              : EdgeInsets.only(left: half)),
      decoration: DashedLineDecoration(
        axis: axis,
        color: side.color,
        strokeWidth: effectiveThickness,
        pattern: dashPattern ?? _stylePattern(lineStyle, effectiveThickness),
      ),
    );
  }

  return SizedBox(
    width: horizontal ? null : effectiveExtent,
    height: horizontal ? effectiveExtent : null,
    child: Center(child: line),
  );
}

/// The lengths of the alternating dashes and gaps of [lineStyle], in logical
/// pixels.
///
/// The pattern is expressed in units of the line's thickness (at least one
/// logical pixel), rounded to whole logical pixels.
List<double> _stylePattern(DividerLineStyle lineStyle, double thickness) {
  final List<int> units = switch (lineStyle) {
    DividerLineStyle.solid => const <int>[1],
    DividerLineStyle.dotted => const <int>[1, 1],
    DividerLineStyle.dashed => const <int>[5, 2],
    DividerLineStyle.dashdotted => const <int>[3, 1, 1, 1],
  };
  final double unit = math.max(thickness, 1.0);
  return <double>[
    for (final int length in units) (length * unit).roundToDouble(),
  ];
}
