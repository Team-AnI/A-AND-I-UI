# Changelog

## 1.3.2

- Fix: `AandiAvatar` with a portrait photo stays a circle. The grid row is pinned to
  the avatar size, so the photo is cropped instead of stretching out of it (AIVE #136).

## 1.3.1

- `AandiAvatarSize.xxl` (96px) and `AandiMenu.above` (menu opens upward), from AIVE huddle view.
- Icon: `network` (`.aandi-i--network`).

## 1.3.0

- Fix: `AandiResizer` drags reliably. Moves after the press come from `window`
  (`pointermove`/`pointerup`/`pointercancel`/`blur`) instead of pointer capture
  on the handle, so the drag survives rebuilds and the pointer crossing iframes
  or editors. `clientX`/`clientY` are read as JS numbers: real mice report
  fractions, and reading them as `int` threw in JS so the drag never started.
- `AandiResizer`: new `axis` (`AandiResizerAxis.column`, the default, or
  `.row` for a height handle where dragging up grows the panel below). Existing
  arguments are unchanged.
- CSS: `.aandi-resizer--row`; while dragging, `body.aandi-resizing` blocks text
  selection and iframe mouse handling and pins the cursor
  (`aandi-resizing--col` / `--row`).
- `AandiNavSection`: `expanded`, `onToggle` (the label becomes a fold button
  with a chevron) and `badge`. CSS `.aandi-nav-section__toggle`, `__label`.
- `AandiSkeleton`: `circle`. New `AandiSkeletonGroup` (one `role="status"`
  label, fades in after 200ms so fast loads do not flash).
- Icons: `arrow-right-left`, `headphones`, `mic`, `mic-off`, `phone-off`, `workflow`.
- These come from the copy in `Team-AnI/AIVE` (`packages/aandi_ui`) after the split.

## 1.2.0

- Add `AandiCard`: bordered surface, optional raised shadow, clickable with Enter.
- Add `AandiProgress`: share-of-a-whole bar with brand/success/warning/danger tones and an indeterminate state.
- Add `AandiStat`: dashboard number with an icon tile, label and hint.
- Add the `--font-mono` token.

## 1.1.0

- New: `AandiTable` / `AandiColumn` (data table; one-line cells, sideways scroll on narrow screens, clickable rows with Enter).
- New: `AandiPagination` (summary + page numbers with gaps) and `aandiPageWindow`.
- New: `AandiToasts` + `AandiToaster` + `AandiToast` (Dart side of the existing toast styles; one at a time, auto-dismiss).
- New: `AandiSkeleton` (Dart side of the existing skeleton style).
- CSS: `.aandi-table*`, `.aandi-pagination`, `.aandi-page`, `.aandi-toaster`.
- Fix: `AandiSelect` showed the first option instead of `value` when first drawn (options now carry `selected`).

## 1.0.0

- First standalone release, split from `Team-AnI/AIVE` `packages/aandi_ui` (history preserved).
- Components: `AandiButton`, `AandiIconButton`, `AandiIcon`, `AandiInput`, `AandiSelect`, `AandiMenu`, `AandiDialog`, `AandiDrawer`, `AandiTabs`, `AandiTag`, `AandiAlert`, `AandiAvatar`, `AandiNavItem`, `AandiEmptyState`, resizer.
- Assets: `tokens.css`, `bundle.css`, Pretendard variable font.
