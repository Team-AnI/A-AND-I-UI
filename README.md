# aandi_ui

The A&I design system for Jaspr apps: the same buttons, dropdowns, inputs,
tags, dialogs and icons as every other A&I service.

- `assets/tokens.css`: colors, type, radii, spacing, shadows (light + dark), Pretendard.
- `assets/bundle.css`: every `aandi-*` component style and the Lucide icon set.
- `lib/`: Jaspr components that emit the matching markup (`AandiButton`,
  `AandiIconButton`, `AandiIcon`, `AandiInput`, `AandiSelect`, `AandiMenu`,
  `AandiDialog`, `AandiDrawer`, `AandiTabs`, `AandiTag`, `AandiAlert`, `AandiAvatar`,
  `AandiNavItem`, `AandiEmptyState`, …).

Apps use the components, never raw class names or colors. Then:

- **Restyle everything** (a color, a radius, how a button looks): replace the two
  CSS files in `assets/` with the new ones from the A&I Design System, run
  `scripts/sync-ui.sh` (local) or rebuild the Docker image. No app code changes.
- **Change markup or behaviour** of a component: edit it here once; every screen
  that uses it follows.

## Setup in an app

```yaml
dependencies:
  aandi_ui:
    path: ../packages/aandi_ui
```

Serve `assets/` at `/aandi/` and link it before the app's own CSS:

```html
<html lang="ko" data-theme="light">
<link rel="stylesheet" href="/aandi/tokens.css">
<link rel="stylesheet" href="/aandi/bundle.css">
```

```dart
AandiButton(label: '새 파일', icon: 'file-plus', variant: AandiButtonVariant.primary, onClick: create)
```

Icon names are the A&I short names (see the Icons page of the design system),
e.g. `search`, `folder`, `file-text`, `more`, `trash`.
