import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'util.dart';

/// A floating menu panel. Place it inside a `position: relative` parent
/// (or [AandiDropdown]); [alignEnd] anchors it to the right edge.
class AandiMenu extends StatelessComponent {
  const AandiMenu({
    required this.children,
    this.alignEnd = false,
    this.above = false,
    this.width,
    this.extraClasses,
    super.key,
  });

  final List<Component> children;
  final bool alignEnd;

  /// Opens upward, for triggers near the bottom of the screen.
  final bool above;
  final int? width;
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls(['aandi-menu', extraClasses]),
      attributes: {
        'role': 'menu',
        'style': [
          'position:absolute',
          above ? 'bottom:calc(100% + 6px);top:auto' : 'top:calc(100% + 6px)',
          alignEnd ? 'right:0;left:auto' : 'left:0',
          '--aandi-origin:${above ? 'bottom' : 'top'} ${alignEnd ? 'right' : 'left'}',
          if (width != null) 'width:${width}px;max-width:none',
        ].join(';'),
      },
      children,
    );
  }
}

/// Wraps a trigger and its menu so the menu positions under the trigger.
class AandiDropdown extends StatelessComponent {
  const AandiDropdown({required this.trigger, required this.open, required this.menu, super.key});

  final Component trigger;
  final bool open;
  final Component menu;

  @override
  Component build(BuildContext context) {
    return div(classes: 'aandi-dropdown', [trigger, if (open) menu]);
  }
}

class AandiMenuItem extends StatelessComponent {
  const AandiMenuItem({
    required this.label,
    this.onClick,
    this.icon,
    this.description,
    this.trailing,
    this.selected,
    this.danger = false,
    this.disabled = false,
    super.key,
  });

  final String label;
  final void Function()? onClick;
  final String? icon;
  final String? description;

  /// Shortcut or count text at the end.
  final String? trailing;

  /// Single-choice state; shows the blue check when true.
  final bool? selected;
  final bool danger;
  final bool disabled;

  @override
  Component build(BuildContext context) {
    return button(
      classes: cls(['aandi-menu__item', danger ? 'aandi-menu__item--danger' : null]),
      attributes: {
        'type': 'button',
        'role': selected == null ? 'menuitem' : 'menuitemradio',
        if (selected != null) 'aria-checked': '$selected',
        if (disabled) 'aria-disabled': 'true',
      },
      onClick: disabled ? null : onClick,
      [
        if (icon != null) AandiIcon(icon!),
        span(classes: 'aandi-menu__text', [
          span([Component.text(label)]),
          if (description != null) span(classes: 'aandi-menu__desc', [Component.text(description!)]),
        ]),
        if (trailing != null) span(classes: 'aandi-menu__trail', [Component.text(trailing!)]),
        if (selected != null) AandiIcon('check', extraClasses: 'aandi-menu__check'),
      ],
    );
  }
}

class AandiMenuLabel extends StatelessComponent {
  const AandiMenuLabel(this.text, {super.key});
  final String text;

  @override
  Component build(BuildContext context) => div(classes: 'aandi-menu__label', [Component.text(text)]);
}

class AandiMenuSeparator extends StatelessComponent {
  const AandiMenuSeparator({super.key});

  @override
  Component build(BuildContext context) => div(classes: 'aandi-menu__sep', attributes: {'role': 'separator'}, []);
}

/// A row in a list you pick from (people, channels): leading visual, title,
/// description and a trailing element. A button, or a label when [control]
/// (a checkbox) is the trailing element so the whole row toggles it.
class AandiListRow extends StatelessComponent {
  const AandiListRow({
    required this.title,
    this.description,
    this.leading,
    this.leadingIcon,
    this.trailing,
    this.onClick,
    this.control,
    super.key,
  });

  final String title;
  final String? description;
  final Component? leading;

  /// A&I icon name, drawn in a gray tile, when there is no [leading].
  final String? leadingIcon;
  final Component? trailing;
  final void Function()? onClick;

  /// A checkbox or radio that the whole row toggles.
  final Component? control;

  @override
  Component build(BuildContext context) {
    final children = <Component>[
      if (leading != null)
        leading!
      else if (leadingIcon != null)
        span(classes: 'aandi-list-row__icon', [AandiIcon(leadingIcon!)]),
      span(classes: 'aandi-list-row__text', [
        span(classes: 'aandi-list-row__title', [Component.text(title)]),
        if (description != null) span(classes: 'aandi-list-row__desc', [Component.text(description!)]),
      ]),
      if (trailing != null) trailing!,
      if (control != null) control!,
    ];
    if (control != null) return label(classes: 'aandi-list-row', children);
    return button(classes: 'aandi-list-row', attributes: {'type': 'button'}, onClick: onClick, children);
  }
}
