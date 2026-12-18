import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'util.dart';

enum AandiFieldSize { sm, md, lg }

String? _controlSize(AandiFieldSize s) => switch (s) {
      AandiFieldSize.sm => 'aandi-control--sm',
      AandiFieldSize.md => null,
      AandiFieldSize.lg => 'aandi-control--lg',
    };

/// A single-line text input in the A&I frame (border, focus halo, error).
///
/// [quiet] is the borderless gray version for sidebar search.
class AandiInput extends StatelessComponent {
  const AandiInput({
    this.value,
    this.placeholder,
    this.onInput,
    this.onKeyDown,
    this.icon,
    this.trailing,
    this.size = AandiFieldSize.md,
    this.quiet = false,
    this.invalid = false,
    this.disabled = false,
    this.type = InputType.text,
    this.extraClasses,
    super.key,
  });

  final String? value;
  final String? placeholder;
  final void Function(String value)? onInput;

  /// Raw keydown handler (Enter to submit, etc.).
  final void Function(dynamic event)? onKeyDown;

  /// Leading A&I icon name.
  final String? icon;

  /// Trailing component: a shortcut hint, a clear button.
  final Component? trailing;
  final AandiFieldSize size;
  final bool quiet;
  final bool invalid;
  final bool disabled;
  final InputType type;
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    return label(
      classes: cls(['aandi-control', _controlSize(size), quiet ? 'aandi-control--quiet' : null, extraClasses]),
      [
        if (icon != null) AandiIcon(icon!),
        input<String>(
          type: type,
          value: value,
          classes: 'aandi-control__input',
          attributes: {
            if (placeholder != null) 'placeholder': placeholder!,
            if (invalid) 'aria-invalid': 'true',
            if (disabled) 'disabled': '',
          },
          onInput: onInput,
          events: {
            if (onKeyDown != null) 'keydown': (e) => onKeyDown!(e),
          },
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// A labelled field: label, control, then hint or error.
class AandiField extends StatelessComponent {
  const AandiField({required this.label, required this.child, this.hint, this.error, this.required = false, super.key});

  final String label;
  final Component child;
  final String? hint;
  final String? error;
  final bool required;

  @override
  Component build(BuildContext context) {
    return div(classes: 'aandi-field', [
      span(classes: 'aandi-field__label', [
        Component.text(label),
        if (required) span(classes: 'aandi-field__required', [Component.text('*')]),
      ]),
      child,
      if (error != null)
        span(classes: 'aandi-field__error', [AandiIcon('alert'), Component.text(error!)])
      else if (hint != null)
        span(classes: 'aandi-field__hint', [Component.text(hint!)]),
    ]);
  }
}

/// A native select styled like the Dropdown trigger.
class AandiSelect extends StatelessComponent {
  const AandiSelect({
    required this.value,
    required this.options,
    required this.onChange,
    this.small = false,
    this.disabled = false,
    super.key,
  });

  final String value;

  /// (value, label) pairs.
  final List<(String, String)> options;
  final void Function(String value) onChange;
  final bool small;
  final bool disabled;

  @override
  Component build(BuildContext context) {
    return span(classes: 'aandi-select-wrap', [
      select(
        classes: cls(['aandi-select', small ? 'aandi-select--sm' : null]),
        value: value,
        attributes: {if (disabled) 'disabled': ''},
        onChange: (v) => onChange(v.isEmpty ? '' : v.first),
        [
          for (final (v, text) in options) option(value: v, [Component.text(text)]),
        ],
      ),
      AandiIcon('chevrons-up-down'),
    ]);
  }
}
