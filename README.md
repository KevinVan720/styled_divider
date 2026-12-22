# styled_divider

[![pub package](https://img.shields.io/pub/v/styled_divider.svg)](https://pub.dev/packages/styled_divider)
[![CI](https://github.com/KevinVan720/styled_divider/actions/workflows/ci.yml/badge.svg)](https://github.com/KevinVan720/styled_divider/actions/workflows/ci.yml)

Flutter's `Divider` and `VerticalDivider` with solid, dotted, dashed and dash-dotted lines, or your own dash pattern.

![The solid, dotted, dashed and dash-dotted line styles](https://raw.githubusercontent.com/KevinVan720/styled_divider/main/screenshots/line_styles.png)

## Which version to use

| Your app imports | Version |
| --- | --- |
| `package:material_ui/material_ui.dart` (Flutter 3.47 or later) | `styled_divider: ^2.0.0` |
| `package:flutter/material.dart` | `styled_divider: ^1.0.6` |

The two libraries have separate themes, so with the wrong version the dividers do not use the theme of your app.

## Getting started

Replace a `Divider` with a `StyledDivider`, and pick a `lineStyle`:

```dart
import 'package:styled_divider/styled_divider.dart';

const StyledDivider(lineStyle: DividerLineStyle.dashed)
```

Use a `StyledVerticalDivider` instead of a `VerticalDivider`. It fills the height of its parent, for example of an `IntrinsicHeight` around a `Row`:

```dart
IntrinsicHeight(
  child: Row(
    children: [
      const Text('128 posts'),
      const StyledVerticalDivider(lineStyle: DividerLineStyle.dotted),
      const Text('312 following'),
    ],
  ),
)
```

| Dotted and dashed | Vertical |
| --- | --- |
| ![Dotted and dashed dividers in a receipt](https://raw.githubusercontent.com/KevinVan720/styled_divider/main/screenshots/receipt.png) | ![Vertical dividers between three numbers](https://raw.githubusercontent.com/KevinVan720/styled_divider/main/screenshots/vertical.png) |

## Line styles

| `DividerLineStyle` | Line | Gap |
| --- | --- | --- |
| `solid` (default) | continuous, exactly like `Divider` | |
| `dotted` | square dots | as long as a dot |
| `dashed` | dashes, 5 times as long as the line is thick | 2 times |
| `dashdotted` | dashes, 3 times as long as the line is thick, and square dots | as long as a dot |

The dashes and gaps scale with the `thickness`, and are at least one logical pixel long.

### Custom patterns

Set `dashPattern` to choose the lengths yourself. They are in logical pixels and do not scale with the `thickness`:

```dart
// Dashes of 8 pixels with gaps of 4 pixels.
const StyledDivider(dashPattern: [8, 4])

// A long dash, a gap, a short dash and a gap.
const StyledDivider(dashPattern: [16, 4, 2, 4])
```

The `lineStyle` is not used if there is a `dashPattern`.

## Size, color and theme

The other parameters are the ones of the built-in dividers:

```dart
const StyledDivider(
  lineStyle: DividerLineStyle.dotted,
  color: Colors.green,
  thickness: 2,
  height: 50, // `width` for a StyledVerticalDivider
  indent: 20,
  endIndent: 20,
)
```

Values that you leave out come from the ambient `DividerTheme` or `ThemeData.dividerTheme`, and then from the same defaults as the built-in dividers. To change all dividers of your app, set the theme:

```dart
MaterialApp(
  theme: ThemeData(
    dividerTheme: const DividerThemeData(thickness: 2, space: 24),
  ),
)
```

There is no `radius` parameter. Solid lines use the `radius` of the `DividerThemeData`.

## More

* The [example](https://github.com/KevinVan720/styled_divider/tree/main/example) shows all of this, with a playground to try the parameters.
* Issues and pull requests are welcome on [GitHub](https://github.com/KevinVan720/styled_divider/issues).
