import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';

/// Page numbers to show around [page] (1-based); null marks a gap (…).
List<int?> aandiPageWindow(int page, int pageCount) {
  if (pageCount <= 7) return [for (var i = 1; i <= pageCount; i++) i];
  final set = <int>{1, pageCount, page - 1, page, page + 1};
  if (page <= 3) set.addAll([2, 3, 4]);
  if (page >= pageCount - 2) set.addAll([pageCount - 3, pageCount - 2, pageCount - 1]);
  final pages = set.where((n) => n >= 1 && n <= pageCount).toList()..sort();
  final out = <int?>[];
  for (var i = 0; i < pages.length; i++) {
    if (i > 0 && pages[i] - pages[i - 1] > 1) out.add(null);
    out.add(pages[i]);
  }
  return out;
}

/// Page navigation under a list. [page] is 1-based. [summary] is the text on
/// the left, e.g. "1–20 / 134명". Hidden pages collapse into "…".
class AandiPagination extends StatelessComponent {
  const AandiPagination({required this.page, required this.pageCount, required this.onChange, this.summary, super.key});

  final int page;
  final int pageCount;
  final void Function(int page) onChange;
  final String? summary;

  @override
  Component build(BuildContext context) {
    final count = pageCount < 1 ? 1 : pageCount;
    return nav(
      classes: 'aandi-pagination',
      attributes: {'aria-label': '페이지'},
      [
        if (summary != null) span([Component.text(summary!)]),
        div(classes: 'aandi-pagination__pages', [
          button(
            classes: 'aandi-page',
            attributes: {'type': 'button', 'aria-label': '이전 페이지'},
            disabled: page <= 1,
            onClick: () => onChange(page - 1),
            [AandiIcon('chevron-left', size: AandiIconSize.sm)],
          ),
          for (final p in aandiPageWindow(page, count))
            if (p == null)
              span(classes: 'aandi-page aandi-page--gap', attributes: {'aria-hidden': 'true'}, [Component.text('…')])
            else
              button(
                classes: 'aandi-page',
                attributes: {'type': 'button', if (p == page) 'aria-current': 'page'},
                onClick: p == page ? null : () => onChange(p),
                [Component.text('$p')],
              ),
          button(
            classes: 'aandi-page',
            attributes: {'type': 'button', 'aria-label': '다음 페이지'},
            disabled: page >= count,
            onClick: () => onChange(page + 1),
            [AandiIcon('chevron-right', size: AandiIconSize.sm)],
          ),
        ]),
      ],
    );
  }
}
