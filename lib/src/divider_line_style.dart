/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport 'styled_divider.dart';
library;

/// The pattern used to draw the line of a [StyledDivider] or a
/// [StyledVerticalDivider].
///
/// The dashes and gaps are measured in units of the divider's thickness (with
/// a minimum unit of one logical pixel) and rounded to whole logical pixels,
/// so thicker lines have proportionally longer dashes. The pattern starts at
/// the left (horizontal) or top (vertical) end of the line.
///
/// Use [StyledDivider.dashPattern] for other patterns.
enum DividerLineStyle {
  /// A continuous line, drawn like Flutter's [Divider] and
  /// [VerticalDivider].
  solid,

  /// Square dots separated by gaps of the same size (pattern 1-1).
  dotted,

  /// Dashes 5 units long separated by gaps 2 units long (pattern 5-2).
  dashed,

  /// Alternating dashes and dots: a dash 3 units long, a gap, a dot and a
  /// gap, each 1 unit long (pattern 3-1-1-1).
  dashdotted,
}
