import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'icon.dart';
import 'status.dart';
import 'util.dart';

/// A bordered surface that groups related content (a server, a course).
/// With [onClick] it lifts on hover and opens with Enter.
class AandiCard extends StatelessComponent {
  const AandiCard({
    required this.children,
    this.raised = false,
    this.onClick,
    this.label,
    this.extraClasses,
    super.key,
  });

  final List<Component> children;
  final bool raised;
  final void Function()? onClick;

  /// Accessible name when the card is clickable.
  final String? label;
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    final click = onClick;
    return div(
      classes: cls([
        'aandi-card',
        raised ? 'aandi-card--raised' : null,
        click != null ? 'aandi-card--interactive' : null,
        extraClasses,
      ]),
      attributes: {
        if (click != null) 'role': 'button',
        if (click != null) 'tabindex': '0',
        if (label != null) 'aria-label': label!,
      },
      events: {
        if (click != null) 'click': (_) => click(),
        if (click != null)
          'keydown': (e) {
            if ((e as web.KeyboardEvent).key == 'Enter' && e.target == e.currentTarget) click();
          },
      },
      children,
    );
  }
}

/// A thin bar for a share of a whole (CPU 38%). [value] is 0–1; null shows
/// the indeterminate animation. [tone]: brand (default), success, warning, danger.
class AandiProgress extends StatelessComponent {
  const AandiProgress({this.value, this.tone = AandiTone.brand, this.label, super.key});

  final double? value;
  final AandiTone tone;

  /// Accessible name, e.g. 'CPU 사용률'.
  final String? label;

  @override
  Component build(BuildContext context) {
    final v = value?.clamp(0.0, 1.0);
    final pct = v == null ? null : (v * 100).round();
    return div(
      classes: cls([
        'aandi-progress',
        v == null ? 'aandi-progress--indeterminate' : null,
        switch (tone) {
          AandiTone.success => 'aandi-progress--success',
          AandiTone.warning => 'aandi-progress--warning',
          AandiTone.danger => 'aandi-progress--danger',
          _ => null,
        },
      ]),
      attributes: {
        'role': 'progressbar',
        'aria-valuemin': '0',
        'aria-valuemax': '100',
        if (pct != null) 'aria-valuenow': '$pct',
        if (label != null) 'aria-label': label!,
        if (pct != null) 'style': '--value:$pct%',
      },
      [div(classes: 'aandi-progress__bar', [])],
    );
  }
}

/// A key number on a dashboard: icon tile + label, the value, an optional hint.
class AandiStat extends StatelessComponent {
  const AandiStat({
    required this.label,
    required this.value,
    this.icon,
    this.hint,
    this.tone = AandiTone.neutral,
    super.key,
  });

  final String label;
  final String value;
  final String? icon;
  final String? hint;

  /// Tints the icon tile: brand, success, warning, danger.
  final AandiTone tone;

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls([
        'aandi-stat',
        switch (tone) {
          AandiTone.brand => 'aandi-stat--brand',
          AandiTone.success => 'aandi-stat--success',
          AandiTone.warning => 'aandi-stat--warning',
          AandiTone.danger => 'aandi-stat--danger',
          _ => null,
        },
      ]),
      [
        div(classes: 'aandi-stat__head', [
          if (icon != null) span(classes: 'aandi-stat__icon', [AandiIcon(icon!)]),
          span([Component.text(label)]),
        ]),
        div(classes: 'aandi-stat__value', [Component.text(value)]),
        if (hint != null) div(classes: 'aandi-stat__hint', [Component.text(hint!)]),
      ],
    );
  }
}
