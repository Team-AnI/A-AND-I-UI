# Changelog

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
