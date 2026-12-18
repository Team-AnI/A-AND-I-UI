import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'button.dart';
import 'util.dart';

/// A modal dialog on a scrim. Clicking the scrim or the close button calls
/// [onClose]. [footer] holds the actions, safest first (취소, then the action).
class AandiDialog extends StatelessComponent {
  const AandiDialog({
    required this.title,
    required this.onClose,
    this.description,
    this.icon,
    this.danger = false,
    this.children = const [],
    this.footer = const [],
    this.width,
    super.key,
  });

  final String title;
  final void Function() onClose;
  final String? description;

  /// A&I icon name for the 40px tile above the title.
  final String? icon;
  final bool danger;
  final List<Component> children;
  final List<Component> footer;
  final int? width;

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'aandi-scrim aandi-root',
      events: {'mousedown': (_) => onClose()},
      [
        div(
          classes: 'aandi-dialog',
          attributes: {
            'role': 'dialog',
            'aria-modal': 'true',
            'aria-label': title,
            if (width != null) 'style': 'width:min(${width}px, 100%)',
          },
          events: {'mousedown': (e) => e.stopPropagation()},
          [
            AandiIconButton(
              icon: 'x',
              label: '닫기',
              size: AandiIconButtonSize.sm,
              extraClasses: 'aandi-dialog__close',
              onClick: onClose,
            ),
            div(classes: 'aandi-dialog__header', [
              if (icon != null)
                div(classes: cls(['aandi-dialog__icon', danger ? 'aandi-dialog__icon--danger' : null]), [
                  span(classes: 'aandi-i aandi-i--$icon', attributes: {'aria-hidden': 'true'}, []),
                ]),
              h2(classes: 'aandi-dialog__title', [Component.text(title)]),
              if (description != null) p(classes: 'aandi-dialog__desc', [Component.text(description!)]),
            ]),
            if (children.isNotEmpty) div(classes: 'aandi-dialog__body', children),
            if (footer.isNotEmpty) div(classes: 'aandi-dialog__footer', footer),
          ],
        ),
      ],
    );
  }
}

/// A radio choice drawn as a bordered tile (title + description).
class AandiChoiceTile extends StatelessComponent {
  const AandiChoiceTile({
    required this.name,
    required this.title,
    required this.checked,
    required this.onSelect,
    this.description,
    super.key,
  });

  final String name;
  final String title;
  final bool checked;
  final void Function() onSelect;
  final String? description;

  @override
  Component build(BuildContext context) {
    return label(classes: 'aandi-check aandi-check--tile', [
      input<bool>(type: InputType.radio, name: name, checked: checked, onChange: (_) => onSelect()),
      span(classes: 'aandi-check__text', [
        span([Component.text(title)]),
        if (description != null) span(classes: 'aandi-check__desc', [Component.text(description!)]),
      ]),
    ]);
  }
}
