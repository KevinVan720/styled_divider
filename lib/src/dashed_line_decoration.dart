import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Strokes a dashed line along the bottom edge (horizontal) or the left edge
/// (vertical) of a box.
///
/// The stroke is centered on that edge.
@immutable
class DashedLineDecoration extends Decoration {
  /// Creates a decoration that strokes a dashed line along [axis].
  const DashedLineDecoration({
    required this.axis,
    required this.color,
    required this.strokeWidth,
    required this.pattern,
  });

  /// The direction of the line.
  final Axis axis;

  /// The color of the dashes.
  final Color color;

  /// The thickness of the line. A line with a [strokeWidth] of 0.0 is one
  /// device pixel thick.
  final double strokeWidth;

  /// The lengths of the alternating dashes and gaps, in logical pixels.
  ///
  /// It is repeated until the end of the line. See [isValidPattern].
  final List<double> pattern;

  /// Whether [pattern] has a dash or a gap to advance with, and no negative
  /// lengths.
  static bool isValidPattern(List<double> pattern) {
    return pattern.every((double length) => length >= 0) &&
        pattern.any((double length) => length > 0);
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _DashedLinePainter(this);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is DashedLineDecoration &&
        other.axis == axis &&
        other.color == color &&
        other.strokeWidth == strokeWidth &&
        listEquals(other.pattern, pattern);
  }

  @override
  int get hashCode =>
      Object.hash(axis, color, strokeWidth, Object.hashAll(pattern));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('strokeWidth', strokeWidth))
      ..add(IterableProperty<double>('pattern', pattern));
  }
}

class _DashedLinePainter extends BoxPainter {
  _DashedLinePainter(this._decoration);

  /// A pattern that repeats more often than this, in logical pixels, is painted
  /// as a continuous line. Its dashes cannot be told apart, and painting them
  /// takes longer the shorter they are, for example while a pattern is animated
  /// from zero.
  static const double _minPeriod = 0.1;

  final DashedLineDecoration _decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size size = configuration.size!;
    final bool horizontal = _decoration.axis == Axis.horizontal;
    final double length = horizontal ? size.width : size.height;
    final Offset start = horizontal ? offset + Offset(0, size.height) : offset;
    final List<double> pattern = _decoration.pattern;

    final Path path = Path();
    void addDash(double from, double to) {
      final Offset a = start + (horizontal ? Offset(from, 0) : Offset(0, from));
      final Offset b = start + (horizontal ? Offset(to, 0) : Offset(0, to));
      path
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }

    if (!DashedLineDecoration.isValidPattern(pattern) ||
        pattern.reduce((double a, double b) => a + b) < _minPeriod) {
      addDash(0, length);
    } else {
      double from = 0;
      for (int i = 0; from < length; i++) {
        final double to = from + pattern[i % pattern.length];
        if (i.isEven) {
          addDash(from, to < length ? to : length);
        }
        from = to;
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = _decoration.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _decoration.strokeWidth,
    );
  }
}
