## [1.0.0] - 12.01.2022

Initial Commit.

## [1.0.1] - 12.01.2022

Fix solid line style bug.

## [1.0.2] - 12.01.2022

Class name change.

## [1.0.3] - 12.05.2022

Fix a bug where the divider is not centered in the given space.

## [1.0.4] - 12.05.2022

Roll back the case for solid line style.

## [1.0.5] - 05.12.2023

Update dependency.

## [1.0.6] - 10.28.2026

- `indent` and `endIndent` of `StyledDivider` now follow the text direction, like `Divider`: in right-to-left text, `indent` is on the right.
- Solid lines use `DividerThemeData.radius`, like `Divider`.
- Allow `dotted_decoration` 3.x.
- Require Dart 3.6 and Flutter 3.27.
- Add API documentation and tests.
- Remove unused platform folders from the package.
- Material 3 defaults are unchanged (a 0.0 thickness, and `ThemeData.dividerColor` for the dotted, dashed and dash-dotted styles). Defaults matching Flutter's `Divider` may come in a future minor release.

## [2.0.0] - 12.21.2026

Breaking changes:

- Use `package:material_ui` instead of the deprecated `package:flutter/material.dart`. The dividers now follow the `Theme` and `DividerTheme` of apps that use `material_ui`, and not the ones of `package:flutter/material.dart`. If your app has not migrated to `material_ui` yet, keep using 1.0.6.
- Require Flutter 3.47 and Dart 3.13.
- The Material 3 defaults now match `Divider`: `thickness` is 1.0 instead of 0.0, and the dotted, dashed and dash-dotted styles use `ColorScheme.outlineVariant` instead of `ThemeData.dividerColor`. To keep the previous look, set `thickness` to 0 and, for these three styles, `color` to `Theme.of(context).dividerColor`.

## [2.0.1] - 12.22.2026

- New README with pictures, and a new example. The package itself did not change.

## [2.1.0] - 12.22.2026

- Add `dashPattern` to `StyledDivider` and `StyledVerticalDivider`, for lines with your own dash and gap lengths. For example, `dashPattern: [8, 4]` draws dashes of 8 pixels with gaps of 4 pixels.
- The package now draws the lines itself and no longer depends on `dotted_decoration`. The existing line styles look the same.
