import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'icon.dart';
import 'util.dart';

/// A row in a sidebar tree. [leading] is an A&I icon name or, with
/// [leadingText], an emoji. [expanded] null means "no children" (no toggle).
class AandiNavItem extends StatelessComponent {
  const AandiNavItem({
    required this.label,
    required this.onSelect,
    this.depth = 0,
    this.current = false,
    this.expanded,
    this.onToggle,
    this.leading,
    this.leadingText,
    this.leadingComponent,
    this.unread = false,
    this.trail,
    this.actions = const [],
    this.draggable = false,
    this.onDragStart,
    this.onDragOver,
    this.onDrop,
    this.onDragEnd,
    this.extraClasses,
    super.key,
  });

  final String label;
  final void Function() onSelect;
  final int depth;
  final bool current;
  final bool? expanded;
  final void Function()? onToggle;
  final String? leading;
  final String? leadingText;

  /// Any leading component (an avatar for a DM). Wins over [leading].
  final Component? leadingComponent;

  /// Bold label: something new inside (unread messages).
  final bool unread;

  /// Small trailing text (child count) or icon names after the label.
  final Component? trail;

  /// Buttons shown on hover (add sub-file …). Use [AandiIconButton] with xs size.
  final List<Component> actions;

  /// Lets the row be dragged (HTML drag and drop). The handlers get the raw
  /// [web.DragEvent]; call `preventDefault()` in [onDragOver] to accept a drop.
  final bool draggable;
  final void Function(web.DragEvent e)? onDragStart;
  final void Function(web.DragEvent e)? onDragOver;
  final void Function(web.DragEvent e)? onDrop;
  final void Function(web.DragEvent e)? onDragEnd;

  /// More classes on the row, e.g. a drop indicator from the caller.
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls(['aandi-nav-item', unread ? 'aandi-nav-item--unread' : null, extraClasses]),
      attributes: {
        'role': 'treeitem',
        'tabindex': '0',
        'style': '--depth:$depth',
        if (current) 'aria-current': 'page',
        if (expanded != null) 'aria-expanded': '$expanded',
        if (draggable) 'draggable': 'true',
      },
      events: {
        'click': (_) => onSelect(),
        'keydown': (e) {
          // A typed cast: `(e as dynamic).key` throws once compiled to JS.
          final key = (e as web.KeyboardEvent).key;
          if (key == 'Enter') onSelect();
          if (expanded != null && ((key == 'ArrowRight' && !expanded!) || (key == 'ArrowLeft' && expanded!))) {
            onToggle?.call();
          }
        },
        if (onDragStart != null) 'dragstart': (e) => onDragStart!(e as web.DragEvent),
        if (onDragOver != null) 'dragover': (e) => onDragOver!(e as web.DragEvent),
        if (onDrop != null) 'drop': (e) => onDrop!(e as web.DragEvent),
        if (onDragEnd != null) 'dragend': (e) => onDragEnd!(e as web.DragEvent),
      },
      [
        if (expanded != null)
          button(
            classes: 'aandi-nav-item__toggle',
            attributes: {'type': 'button', 'aria-label': expanded! ? '접기' : '펼치기', 'tabindex': '-1'},
            events: {
              'click': (e) {
                e.stopPropagation();
                onToggle?.call();
              },
            },
            [AandiIcon('chevron-right')],
          )
        else
          span(classes: 'aandi-nav-item__toggle aandi-nav-item__toggle--empty', []),
        if (leadingComponent != null)
          leadingComponent!
        else if (leadingText != null)
          span(classes: 'aandi-nav-item__emoji', [Component.text(leadingText!)])
        else if (leading != null)
          AandiIcon(leading!),
        span(
          classes: 'aandi-nav-item__label',
          events: {
            // Ellipsized label: show the full text as a tooltip. Checked on
            // hover because only then is the rendered width known.
            'mouseenter': (e) {
              final el = e.currentTarget as web.HTMLElement;
              el.title = el.scrollWidth > el.clientWidth ? label : '';
            },
          },
          [Component.text(label)],
        ),
        if (trail != null) span(classes: 'aandi-nav-item__trail', [trail!]),
        for (final a in actions) span(classes: cls(['aandi-nav-item__action']), [a]),
      ],
    );
  }
}

/// Small gray section header in a sidebar, with optional actions on the right.
///
/// With [onToggle] the label becomes a button that folds the section
/// (`aria-expanded`, chevron like [AandiNavItem]). [expanded] defaults to true;
/// the caller decides what to hide. [badge] shows after the label, e.g. an
/// unread count while folded.
class AandiNavSection extends StatelessComponent {
  const AandiNavSection({
    required this.label,
    this.actions = const [],
    this.expanded = true,
    this.onToggle,
    this.badge,
    super.key,
  });

  final String label;
  final List<Component> actions;
  final bool expanded;
  final void Function()? onToggle;
  final Component? badge;

  @override
  Component build(BuildContext context) {
    return div(classes: 'aandi-nav-section', [
      if (onToggle != null)
        button(
          classes: 'aandi-nav-section__toggle',
          attributes: {'type': 'button', 'aria-expanded': '$expanded', 'title': expanded ? '$label 접기' : '$label 펼치기'},
          events: {'click': (_) => onToggle!()},
          [
            AandiIcon('chevron-right', size: AandiIconSize.xs),
            span(classes: 'aandi-nav-section__label', [Component.text(label)]),
            if (badge != null) badge!,
          ],
        )
      else
        span([Component.text(label), if (badge != null) badge!]),
      if (actions.isNotEmpty) span(attributes: {'style': 'display:flex;gap:2px'}, actions),
    ]);
  }
}
