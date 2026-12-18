import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'util.dart';

/// A floating menu panel. Place it inside a `position: relative` parent
/// (or [AandiDropdown]); [alignEnd] anchors it to the right edge.
class AandiMenu extends StatelessComponent {
  const AandiMenu({required this.children, this.alignEnd = false, this.width, this.extraClasses, super.key});

  final List<Component> children;
  final bool alignEnd;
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
          'top:calc(100% + 6px)',
          alignEnd ? 'right:0;left:auto' : 'left:0',
          alignEnd ? '--aandi-origin:top right' : '--aandi-origin:top left',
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
