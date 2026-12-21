import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'util.dart';

/// How a column's cells look.
enum AandiCellKind {
  text,

  /// Bold text, e.g. the row's name.
  strong,

  /// Right-aligned tabular numbers.
  num,

  /// Monospace, for ids and codes.
  mono,

  /// Gray secondary text.
  muted,

  /// Shrinks to its buttons, right-aligned.
  actions,

  /// Long text that may wrap onto several lines (cells stay on one line otherwise).
  wrap,
}

/// A column of an [AandiTable]: its header and how to draw a row's cell.
class AandiColumn<T> {
  const AandiColumn({required this.header, required this.cell, this.kind = AandiCellKind.text, this.width});

  final String header;
  final Component Function(T row) cell;
  final AandiCellKind kind;

  /// A CSS width for the column, e.g. `120px` or `20%`.
  final String? width;
}

String? _cellClass(AandiCellKind k) => switch (k) {
  AandiCellKind.text => null,
  AandiCellKind.strong => 'aandi-table__cell--strong',
  AandiCellKind.num => 'aandi-table__cell--num',
  AandiCellKind.mono => 'aandi-table__cell--mono',
  AandiCellKind.muted => 'aandi-table__cell--muted',
  AandiCellKind.actions => 'aandi-table__cell--actions',
  AandiCellKind.wrap => 'aandi-table__cell--wrap',
};

/// A data table. Cells stay on one line and the frame scrolls sideways when
/// the table is wider than the screen. With [onRowClick] rows are clickable and keyboard
/// focusable (Enter opens). [empty] replaces the body when [rows] is empty.
class AandiTable<T> extends StatelessComponent {
  const AandiTable({
    required this.columns,
    required this.rows,
    this.rowKey,
    this.onRowClick,
    this.empty,
    this.compact = false,
    this.caption,
    super.key,
  });

  final List<AandiColumn<T>> columns;
  final List<T> rows;

  /// A stable key per row (an id), so row state survives re-sorting.
  final String Function(T row)? rowKey;
  final void Function(T row)? onRowClick;
  final Component? empty;
  final bool compact;

  /// Accessible name of the table.
  final String? caption;

  @override
  Component build(BuildContext context) {
    final click = onRowClick;
    return div(classes: 'aandi-table-wrap', [
      table(
        classes: cls([
          'aandi-table',
          compact ? 'aandi-table--compact' : null,
          click != null ? 'aandi-table--interactive' : null,
        ]),
        attributes: {if (caption != null) 'aria-label': caption!},
        [
          thead([
            tr([
              for (final c in columns)
                th(
                  classes: _cellClass(c.kind),
                  attributes: {'scope': 'col', if (c.width != null) 'style': 'width:${c.width}'},
                  [Component.text(c.header)],
                ),
            ]),
          ]),
          tbody([
            if (rows.isEmpty && empty != null)
              tr(classes: 'aandi-table__empty', [
                td(attributes: {'colspan': '${columns.length}'}, [empty!]),
              ])
            else
              for (final r in rows)
                tr(
                  key: rowKey == null ? null : ValueKey(rowKey!(r)),
                  attributes: {if (click != null) 'tabindex': '0'},
                  events: {
                    if (click != null) 'click': (_) => click(r),
                    if (click != null)
                      'keydown': (e) {
                        final ev = e as web.KeyboardEvent;
                        if (ev.key == 'Enter' && ev.target == ev.currentTarget) click(r);
                      },
                  },
                  [
                    for (final c in columns) td(classes: _cellClass(c.kind), [c.cell(r)]),
                  ],
                ),
          ]),
        ],
      ),
    ]);
  }
}
