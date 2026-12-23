import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:styled_divider/src/dashed_line_decoration.dart';
import 'package:styled_divider/styled_divider.dart';

import 'test_utils.dart';

void main() {
  Future<List<Dash>> horizontalDashes(
    WidgetTester tester,
    List<double> pattern, {
    double width = 40,
    double thickness = 2,
  }) async {
    await tester.pumpWidget(
      hostHorizontal(
        StyledDivider(thickness: thickness, dashPattern: pattern),
        width: width,
      ),
    );
    return paintedDashes<StyledDivider>(tester).dashes;
  }

  testWidgets('draws the dashes and gaps of the pattern', (
    WidgetTester tester,
  ) async {
    final List<Dash> dashes = await horizontalDashes(tester, <double>[12, 6]);
    expect(dashes.map((Dash d) => d.start.dx), <double>[0, 18, 36]);
    // The last dash is cut at the end of the line.
    expect(dashes.map((Dash d) => d.length), <double>[12, 12, 4]);
  });

  testWidgets('vertical dividers start at the top', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      hostVertical(
        const StyledVerticalDivider(
          thickness: 2,
          indent: 10,
          dashPattern: <double>[12, 6],
        ),
        height: 50,
      ),
    );
    final List<Dash> dashes = paintedDashes<StyledVerticalDivider>(tester)
        .dashes;
    expect(dashes.map((Dash d) => d.start.dy), <double>[0, 18, 36]);
    expect(dashes.map((Dash d) => d.length), <double>[12, 12, 4]);
  });

  testWidgets('patterns can have more than two lengths', (
    WidgetTester tester,
  ) async {
    final List<Dash> dashes = await horizontalDashes(tester, <double>[
      10,
      2,
      4,
      2,
    ]);
    expect(dashes.map((Dash d) => d.start.dx), <double>[0, 12, 18, 30, 36]);
    expect(dashes.map((Dash d) => d.length), <double>[10, 4, 10, 4, 4]);
  });

  testWidgets('dashes and gaps swap in patterns with an odd length', (
    WidgetTester tester,
  ) async {
    expect(
      (await horizontalDashes(tester, <double>[
        8,
      ])).map((Dash d) => (d.start.dx, d.length)),
      <(double, double)>[(0, 8), (16, 8), (32, 8)],
    );
    expect(
      (await horizontalDashes(tester, <double>[
        8,
        2,
        4,
      ])).map((Dash d) => (d.start.dx, d.length)),
      <(double, double)>[(0, 8), (10, 4), (22, 2), (28, 8), (38, 2)],
    );
  });

  testWidgets('lengths do not need to be whole numbers', (
    WidgetTester tester,
  ) async {
    final List<Dash> dashes = await horizontalDashes(tester, <double>[
      2.5,
      1.5,
    ], width: 10);
    expect(dashes.map((Dash d) => d.start.dx), <double>[0, 4, 8]);
    expect(dashes.map((Dash d) => d.length), <double>[2.5, 2.5, 2]);
  });

  testWidgets('the pattern does not scale with the thickness', (
    WidgetTester tester,
  ) async {
    for (final double thickness in <double>[0, 1, 6]) {
      final List<Dash> dashes = await horizontalDashes(tester, <double>[
        12,
        6,
      ], thickness: thickness);
      expect(dashes.map((Dash d) => d.start.dx), <double>[0, 18, 36]);
    }
  });

  testWidgets('a length can be zero, or less than a pixel', (
    WidgetTester tester,
  ) async {
    List<Dash> dashes = await horizontalDashes(tester, <double>[8, 0, 2, 10]);
    expect(dashes.map((Dash d) => d.start.dx), <double>[0, 8, 20, 28]);
    expect(dashes.map((Dash d) => d.length), <double>[8, 2, 8, 2]);

    dashes = await horizontalDashes(tester, <double>[0.5, 0.5], width: 2);
    expect(dashes.map((Dash d) => d.start.dx), <double>[0, 1]);
    expect(dashes.map((Dash d) => d.length), <double>[0.5, 0.5]);
  });

  testWidgets('replaces the lineStyle, and nothing else', (
    WidgetTester tester,
  ) async {
    final ThemeData theme = m3Theme.copyWith(
      dividerTheme: const DividerThemeData(
        color: Colors.teal,
        thickness: 3,
        space: 30,
        indent: 5,
      ),
    );
    for (final DividerLineStyle style in DividerLineStyle.values) {
      await tester.pumpWidget(
        hostHorizontal(
          StyledDivider(lineStyle: style, dashPattern: const <double>[8, 4]),
          theme: theme,
        ),
      );
      expect(
        lineDecoration<StyledDivider>(tester),
        isDashedLine(
          axis: Axis.horizontal,
          color: Colors.teal,
          strokeWidth: 3,
          pattern: <double>[8, 4],
        ),
      );
      expect(
        dividerRect<StyledDivider>(tester),
        const Rect.fromLTWH(0, 0, 200, 30),
      );
      expect(lineRect<StyledDivider>(tester).left, 5);
    }
  });

  testWidgets('invalid patterns are rejected', (WidgetTester tester) async {
    for (final List<double> pattern in <List<double>>[
      <double>[],
      <double>[0],
      <double>[0, 0],
      <double>[4, -1],
      <double>[double.nan, 4],
    ]) {
      await tester.pumpWidget(
        hostHorizontal(StyledDivider(key: UniqueKey(), dashPattern: pattern)),
      );
      expect(
        tester.takeException(),
        isAssertionError.having(
          (AssertionError e) => e.message,
          'message',
          contains('$pattern'),
        ),
      );
    }
  });

  group('DashedLineDecoration', () {
    DashedLineDecoration decoration({
      Axis axis = Axis.horizontal,
      Color color = Colors.red,
      double strokeWidth = 2,
      List<double> pattern = const <double>[8, 4],
    }) {
      return DashedLineDecoration(
        axis: axis,
        color: color,
        strokeWidth: strokeWidth,
        pattern: pattern,
      );
    }

    // In release mode there are no assertions. These patterns must not freeze
    // the app.
    test('paints a continuous line for a pattern without a length', () {
      for (final List<double> pattern in <List<double>>[
        <double>[],
        <double>[0, 0],
        <double>[4, -4],
        <double>[1e-20],
        <double>[0.01, 0.01],
      ]) {
        final List<PathMetric> lines = <PathMetric>[];
        final BoxPainter painter = decoration(pattern: pattern)
            .createBoxPainter();
        expect(
          (Canvas canvas) => painter.paint(
            canvas,
            Offset.zero,
            const ImageConfiguration(size: Size(50, 10)),
          ),
          paints..something((Symbol method, List<dynamic> arguments) {
            lines.addAll((arguments.first as Path).computeMetrics());
            return method == #drawPath;
          }),
        );
        expect(lines.single.length, 50, reason: '$pattern');
        painter.dispose();
      }
    });

    test('equality', () {
      final DashedLineDecoration a = decoration();
      expect(a, decoration(pattern: <double>[8, 4]));
      expect(a.hashCode, decoration(pattern: <double>[8, 4]).hashCode);
      expect(a, isNot(decoration(axis: Axis.vertical)));
      expect(a, isNot(decoration(color: Colors.blue)));
      expect(a, isNot(decoration(strokeWidth: 3)));
      expect(a, isNot(decoration(pattern: <double>[8, 5])));
      expect(a, isNot(const BoxDecoration()));
    });

    test('describes itself', () {
      final DiagnosticPropertiesBuilder builder = DiagnosticPropertiesBuilder();
      decoration().debugFillProperties(builder);
      expect(
        builder.properties.map((DiagnosticsNode p) => p.name),
        containsAll(<String>['axis', 'color', 'strokeWidth', 'pattern']),
      );
    });
  });
}
