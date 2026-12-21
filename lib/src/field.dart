import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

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
          // The raw string for every type: jaspr would hand date and time
          // inputs over as DateTime (and throw on an empty one).
          events: {
            if (onInput != null) 'input': (e) => onInput!((e.target as web.HTMLInputElement).value),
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
          // `selected` on the option too: the select's value alone is applied
          // before its options exist, and the browser falls back to the first.
          for (final (v, text) in options) option(value: v, selected: v == value, [Component.text(text)]),
        ],
      ),
      AandiIcon('chevrons-up-down'),
    ]);
  }
}

/// A multi-line text input in the A&I frame. Uncontrolled: the browser keeps
/// what is typed; give it a new [key] to clear it. [plain] drops the frame
/// (for a host that draws its own, like a message composer).
class AandiTextarea extends StatelessComponent {
  const AandiTextarea({
    this.initialText = '',
    this.placeholder,
    this.rows = 3,
    this.onInput,
    this.onKeyDown,
    this.onBlur,
    this.plain = false,
    this.ariaLabel,
    this.extraClasses,
    this.attributes,
    super.key,
  });

  final String initialText;
  final String? placeholder;
  final int rows;
  final void Function(String value)? onInput;
  final void Function(dynamic event)? onKeyDown;
  final void Function()? onBlur;
  final bool plain;

  /// Accessible name when there is no visible label.
  final String? ariaLabel;
  final String? extraClasses;
  final Map<String, String>? attributes;

  @override
  Component build(BuildContext context) {
    final area = textarea(
      classes: plain ? cls(['aandi-textarea-plain', extraClasses]) : 'aandi-control__input',
      rows: rows,
      placeholder: placeholder,
      attributes: {if (ariaLabel != null) 'aria-label': ariaLabel!, ...?attributes},
      onInput: onInput,
      events: {if (onKeyDown != null) 'keydown': (e) => onKeyDown!(e), if (onBlur != null) 'blur': (_) => onBlur!()},
      [if (initialText.isNotEmpty) Component.text(initialText)],
    );
    if (plain) return area;
    return label(classes: cls(['aandi-control', 'aandi-control--area', extraClasses]), [area]);
  }
}

/// A checkbox with an optional label and description.
class AandiCheckbox extends StatelessComponent {
  const AandiCheckbox({
    required this.checked,
    required this.onChanged,
    this.text,
    this.description,
    this.ariaLabel,
    this.disabled = false,
    this.small = false,
    super.key,
  });

  final bool checked;
  final void Function(bool value) onChanged;

  /// The visible label.
  final String? text;
  final String? description;

  /// Accessible name when [text] is not shown.
  final String? ariaLabel;
  final bool disabled;
  final bool small;

  @override
  Component build(BuildContext context) {
    final box = input<bool>(
      type: InputType.checkbox,
      checked: checked,
      attributes: {if (ariaLabel != null) 'aria-label': ariaLabel!, if (disabled) 'disabled': ''},
      onChange: (v) => onChanged(v),
    );
    return label(classes: cls(['aandi-check', small ? 'aandi-check--sm' : null]), [
      box,
      if (text != null)
        span(classes: 'aandi-check__text', [
          span([Component.text(text!)]),
          if (description != null) span(classes: 'aandi-check__desc', [Component.text(description!)]),
        ]),
    ]);
  }
}

/// An on/off switch (`.aandi-switch`): for settings that apply at once, like
/// turning a workflow on. Use [AandiCheckbox] for choices that are submitted.
class AandiSwitch extends StatelessComponent {
  const AandiSwitch({
    required this.checked,
    required this.onChanged,
    this.text,
    this.ariaLabel,
    this.disabled = false,
    this.small = false,
    super.key,
  });

  final bool checked;
  final void Function(bool value) onChanged;

  /// The visible label, after the switch.
  final String? text;

  /// Accessible name when [text] is not shown.
  final String? ariaLabel;
  final bool disabled;
  final bool small;

  @override
  Component build(BuildContext context) {
    return label(classes: cls(['aandi-switch', small ? 'aandi-switch--sm' : null]), [
      input<bool>(
        type: InputType.checkbox,
        checked: checked,
        attributes: {
          'role': 'switch',
          'aria-checked': '$checked',
          if (ariaLabel != null) 'aria-label': ariaLabel!,
          if (disabled) 'disabled': '',
        },
        onChange: (v) => onChanged(v),
      ),
      if (text != null) Component.text(text!),
    ]);
  }
}
