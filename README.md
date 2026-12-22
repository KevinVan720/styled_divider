# styled_divider

Divider widgets with different line styles: solid, dotted, dashed and dash-dotted.

## Which version to use

| Your app imports | Version |
| --- | --- |
| `package:material_ui/material_ui.dart` (Flutter 3.47 or later) | `styled_divider: ^2.0.0` |
| `package:flutter/material.dart` | `styled_divider: ^1.0.6` |

The two libraries have separate themes, so with the wrong version the dividers do not use the theme
of your app.

## Getting Started

Use the `StyledDivider` and `StyledVerticalDivider` widgets.

```dart
const divider = StyledDivider(
  color: Colors.green,
  height: 50,
  thickness: 2,
  lineStyle: DividerLineStyle.dotted,
  indent: 20,
  endIndent: 20,
);

const verticalDivider = StyledVerticalDivider(
  color: Colors.green,
  width: 50,
  thickness: 2,
  lineStyle: DividerLineStyle.dotted,
  indent: 20,
  endIndent: 20,
);
```

The interface is exactly like the built-in `Divider` (and `VerticalDivider`) widget except for the
`lineStyle` parameter (there is no `radius` parameter). Like the built-in dividers, values that are
not given come from the ambient `DividerTheme` / `ThemeData.dividerTheme`.

The defaults are the same as the ones of the built-in dividers.

Currently, only four line styles are supported:
- `DividerLineStyle.solid`
- `DividerLineStyle.dotted`
- `DividerLineStyle.dashed`
- `DividerLineStyle.dashdotted`

The dashes and gaps scale with the `thickness` of the line.
