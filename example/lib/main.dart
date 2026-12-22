import 'package:material_ui/material_ui.dart';
import 'package:styled_divider/styled_divider.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'styled_divider example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const GalleryPage(),
    );
  }
}

/// Shows one example per card.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('styled_divider')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              Example(title: 'Line styles', child: LineStylesExample()),
              Example(title: 'Custom patterns', child: PatternsExample()),
              Example(title: 'Receipt', child: ReceiptExample()),
              Example(title: 'Vertical', child: VerticalExample()),
              Example(title: 'DividerTheme', child: ThemeExample()),
              Example(title: 'Try it', child: PlaygroundExample()),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card with a [title] above its [child].
class Example extends StatelessWidget {
  const Example({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Every [DividerLineStyle].
class LineStylesExample extends StatelessWidget {
  const LineStylesExample({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        for (final lineStyle in DividerLineStyle.values)
          Row(
            children: [
              SizedBox(width: 100, child: Text(lineStyle.name)),
              Expanded(
                child: StyledDivider(
                  lineStyle: lineStyle,
                  thickness: 2,
                  height: 32,
                  color: color,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Lines with a [StyledDivider.dashPattern], in logical pixels.
class PatternsExample extends StatelessWidget {
  const PatternsExample({super.key});

  static const List<List<double>> _patterns = [
    [12, 4],
    [2, 6],
    [16, 4, 2, 4],
  ];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        for (final pattern in _patterns)
          Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(pattern.map((length) => length.round()).join(', ')),
              ),
              Expanded(
                child: StyledDivider(
                  dashPattern: pattern,
                  thickness: 2,
                  height: 32,
                  color: color,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Dividers without a color or thickness look like the ones of Material.
class ReceiptExample extends StatelessWidget {
  const ReceiptExample({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line(String item, String price, {TextStyle? style}) {
      return Row(
        children: [
          Expanded(child: Text(item, style: style)),
          Text(price, style: style),
        ],
      );
    }

    return Column(
      children: [
        line('Coffee', r'$3.50'),
        const StyledDivider(lineStyle: DividerLineStyle.dotted),
        line('Croissant', r'$2.75'),
        const StyledDivider(lineStyle: DividerLineStyle.dashed, height: 32),
        line('Total', r'$6.25', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

/// A [StyledVerticalDivider] fills the height of its parent, for example of an
/// [IntrinsicHeight].
class VerticalExample extends StatelessWidget {
  const VerticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    Widget number(String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label),
          ],
        ),
      );
    }

    const divider = StyledVerticalDivider(
      lineStyle: DividerLineStyle.dashed,
      thickness: 2,
    );

    return IntrinsicHeight(
      child: Row(
        children: [
          number('128', 'posts'),
          divider,
          number('4.2k', 'followers'),
          divider,
          number('312', 'following'),
        ],
      ),
    );
  }
}

/// Dividers follow the [DividerTheme], like the ones of Material.
class ThemeExample extends StatelessWidget {
  const ThemeExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DividerTheme(
      data: DividerThemeData(
        color: Theme.of(context).colorScheme.tertiary,
        thickness: 3,
        space: 24,
        indent: 24,
        endIndent: 24,
      ),
      child: const Column(
        children: [
          StyledDivider(lineStyle: DividerLineStyle.dotted),
          StyledDivider(lineStyle: DividerLineStyle.dashdotted),
        ],
      ),
    );
  }
}

/// Changes the parameters of a divider.
class PlaygroundExample extends StatefulWidget {
  const PlaygroundExample({super.key});

  @override
  State<PlaygroundExample> createState() => _PlaygroundExampleState();
}

class _PlaygroundExampleState extends State<PlaygroundExample> {
  DividerLineStyle _lineStyle = DividerLineStyle.dashdotted;
  double _thickness = 4;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StyledDivider(
          lineStyle: _lineStyle,
          thickness: _thickness,
          height: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        DropdownButton<DividerLineStyle>(
          value: _lineStyle,
          onChanged: (lineStyle) => setState(() => _lineStyle = lineStyle!),
          items: [
            for (final lineStyle in DividerLineStyle.values)
              DropdownMenuItem(value: lineStyle, child: Text(lineStyle.name)),
          ],
        ),
        Slider(
          label: 'Thickness: ${_thickness.round()}',
          value: _thickness,
          max: 12,
          divisions: 12,
          onChanged: (thickness) => setState(() => _thickness = thickness),
        ),
      ],
    );
  }
}
