import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'util.dart';

enum AandiButtonVariant { primary, ink, secondary, outline, ghost, danger, dangerSoft, link }

enum AandiButtonSize { xs, sm, md, lg }

String _variantClass(AandiButtonVariant v) => switch (v) {
  AandiButtonVariant.primary => 'aandi-btn--primary',
  AandiButtonVariant.ink => 'aandi-btn--ink',
  AandiButtonVariant.secondary => '',
  AandiButtonVariant.outline => 'aandi-btn--outline',
  AandiButtonVariant.ghost => 'aandi-btn--ghost',
  AandiButtonVariant.danger => 'aandi-btn--danger',
  AandiButtonVariant.dangerSoft => 'aandi-btn--danger-soft',
  AandiButtonVariant.link => 'aandi-btn--link',
};

String _sizeClass(AandiButtonSize s) => switch (s) {
  AandiButtonSize.xs => 'aandi-btn--xs',
  AandiButtonSize.sm => 'aandi-btn--sm',
  AandiButtonSize.md => '',
  AandiButtonSize.lg => 'aandi-btn--lg',
};

/// A labelled action. One [AandiButtonVariant.primary] per screen.
///
/// [busy] shows a spinner but keeps the width; [disabled] blocks clicks.
class AandiButton extends StatelessComponent {
  const AandiButton({
    required this.label,
    this.onClick,
    this.variant = AandiButtonVariant.secondary,
    this.size = AandiButtonSize.md,
    this.icon,
    this.trailingIcon,
    this.leading,
    this.disabled = false,
    this.busy = false,
    this.block = false,
    this.pill = false,
    this.attributes,
    this.extraClasses,
    super.key,
  });

  final String label;
  final void Function()? onClick;
  final AandiButtonVariant variant;
  final AandiButtonSize size;

  /// A&I icon names, before / after the label.
  final String? icon;
  final String? trailingIcon;

  /// A component before the label instead of an icon (an avatar stack).
  final Component? leading;
  final bool disabled;
  final bool busy;
  final bool block;
  final bool pill;
  final Map<String, String>? attributes;
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    return button(
      classes: cls([
        'aandi-btn',
        extraClasses,
        _variantClass(variant),
        _sizeClass(size),
        block ? 'aandi-btn--block' : null,
        pill ? 'aandi-btn--pill' : null,
      ]),
      disabled: disabled,
      attributes: {'type': 'button', if (busy) 'aria-busy': 'true', ...?attributes},
      onClick: disabled || busy ? null : onClick,
      [
        if (leading != null) leading! else if (icon != null) AandiIcon(icon!),
        span([Component.text(label)]),
        if (trailingIcon != null) AandiIcon(trailingIcon!),
      ],
    );
  }
}

enum AandiIconButtonVariant { ghost, outline, soft, primary }

enum AandiIconButtonSize { xs, sm, md, lg }

/// An icon-only action. [label] becomes `aria-label` and the hover title.
class AandiIconButton extends StatelessComponent {
  const AandiIconButton({
    required this.icon,
    required this.label,
    this.onClick,
    this.variant = AandiIconButtonVariant.ghost,
    this.size = AandiIconButtonSize.md,
    this.pressed,
    this.expanded,
    this.round = false,
    this.disabled = false,
    this.badge,
    this.extraClasses,
    this.child,
    super.key,
  });

  final String icon;
  final String label;
  final void Function()? onClick;
  final AandiIconButtonVariant variant;
  final AandiIconButtonSize size;

  /// Toggle state (`aria-pressed`), e.g. the comments panel button.
  final bool? pressed;

  /// Menu trigger state (`aria-expanded`).
  final bool? expanded;
  final bool round;
  final bool disabled;

  /// Count shown in a red badge; null or 0 hides it.
  final int? badge;
  final String? extraClasses;

  /// Replaces the icon, e.g. an avatar as the profile menu trigger.
  final Component? child;

  @override
  Component build(BuildContext context) {
    final count = badge ?? 0;
    return button(
      classes: cls([
        'aandi-icon-btn',
        switch (variant) {
          AandiIconButtonVariant.ghost => null,
          AandiIconButtonVariant.outline => 'aandi-icon-btn--outline',
          AandiIconButtonVariant.soft => 'aandi-icon-btn--soft',
          AandiIconButtonVariant.primary => 'aandi-icon-btn--primary',
        },
        switch (size) {
          AandiIconButtonSize.xs => 'aandi-icon-btn--xs',
          AandiIconButtonSize.sm => 'aandi-icon-btn--sm',
          AandiIconButtonSize.md => null,
          AandiIconButtonSize.lg => 'aandi-icon-btn--lg',
        },
        round ? 'aandi-icon-btn--round' : null,
        extraClasses,
      ]),
      disabled: disabled,
      attributes: {
        'type': 'button',
        'aria-label': label,
        'title': label,
        if (pressed != null) 'aria-pressed': '$pressed',
        if (expanded != null) 'aria-expanded': '$expanded',
      },
      events: {
        'click': (e) {
          // Icon buttons often sit inside clickable rows (tree items).
          e.stopPropagation();
          if (!disabled) onClick?.call();
        },
      },
      [
        child ?? AandiIcon(icon),
        if (count > 0) span(classes: 'aandi-badge', [Component.text(count > 99 ? '99+' : '$count')]),
      ],
    );
  }
}
