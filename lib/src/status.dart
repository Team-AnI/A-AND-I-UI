import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'util.dart';

enum AandiTone { neutral, brand, success, warning, danger, ink }

String? _tone(String prefix, AandiTone t) => t == AandiTone.neutral ? null : '$prefix--${t.name}';

/// A status label (A&I "완료" badge). Not clickable.
class AandiTag extends StatelessComponent {
  const AandiTag(this.label, {this.tone = AandiTone.neutral, this.icon, this.dot = false, super.key});

  final String label;
  final AandiTone tone;
  final String? icon;

  /// Shows a pulsing dot instead of an icon (live states).
  final bool dot;

  @override
  Component build(BuildContext context) {
    return span(classes: cls(['aandi-tag', _tone('aandi-tag', tone)]), [
      if (dot)
        span(
          classes: cls(['aandi-dot', 'aandi-dot--pulse', tone == AandiTone.warning ? 'aandi-dot--warning' : null]),
          [],
        )
      else if (icon != null)
        AandiIcon(icon!),
      Component.text(label),
    ]);
  }
}

/// An inline message that stays until its cause is fixed.
class AandiAlert extends StatelessComponent {
  const AandiAlert({
    required this.message,
    this.title,
    this.tone = AandiTone.brand,
    this.actions = const [],
    super.key,
  });

  final String message;
  final String? title;
  final AandiTone tone;
  final List<Component> actions;

  @override
  Component build(BuildContext context) {
    final icon = switch (tone) {
      AandiTone.success => 'success',
      AandiTone.warning => 'warning',
      AandiTone.danger => 'error',
      _ => 'info',
    };
    return div(
      classes: cls(['aandi-alert', tone == AandiTone.brand ? null : _tone('aandi-alert', tone)]),
      attributes: {'role': tone == AandiTone.danger ? 'alert' : 'status'},
      [
        AandiIcon(icon),
        div(classes: 'aandi-alert__body', [
          if (title != null) span(classes: 'aandi-alert__title', [Component.text(title!)]),
          span(classes: 'aandi-alert__desc', [Component.text(message)]),
        ]),
        if (actions.isNotEmpty) div(classes: 'aandi-alert__actions', actions),
      ],
    );
  }
}

/// What an empty list or panel shows.
class AandiEmptyState extends StatelessComponent {
  const AandiEmptyState({
    required this.title,
    this.icon = 'folder-open',
    this.description,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String icon;
  final String? description;
  final List<Component> actions;

  @override
  Component build(BuildContext context) {
    return div(classes: 'aandi-empty', [
      div(classes: 'aandi-empty__icon', [AandiIcon(icon)]),
      h3(classes: 'aandi-empty__title', [Component.text(title)]),
      if (description != null) p(classes: 'aandi-empty__desc', [Component.text(description!)]),
      if (actions.isNotEmpty) div(classes: 'aandi-empty__actions', actions),
    ]);
  }
}

class AandiSpinner extends StatelessComponent {
  const AandiSpinner({this.large = false, super.key});
  final bool large;

  @override
  Component build(BuildContext context) => span(
    classes: cls(['aandi-spinner', large ? 'aandi-spinner--lg aandi-spinner--brand' : null]),
    attributes: {'role': 'status', 'aria-label': '불러오는 중'},
    [],
  );
}

/// A keyboard key cap.
class AandiKbd extends StatelessComponent {
  const AandiKbd(this.keys, {super.key});
  final List<String> keys;

  @override
  Component build(BuildContext context) {
    return span(classes: 'aandi-kbd-group', [
      for (final k in keys) span(classes: 'aandi-kbd', [Component.text(k)]),
    ]);
  }
}

/// A count in a pill (unread mentions). Hidden when [count] is 0.
class AandiCountBadge extends StatelessComponent {
  const AandiCountBadge(this.count, {this.tone = AandiTone.danger, super.key});

  final int count;

  /// danger (red, default), brand (blue) or neutral (gray).
  final AandiTone tone;

  @override
  Component build(BuildContext context) {
    if (count <= 0) return span([]);
    return span(
      classes: cls([
        'aandi-badge',
        'aandi-badge--inline',
        switch (tone) {
          AandiTone.brand => 'aandi-badge--brand',
          AandiTone.neutral => 'aandi-badge--neutral',
          _ => null,
        },
      ]),
      [Component.text(count > 99 ? '99+' : '$count')],
    );
  }
}

/// A gray shimmering placeholder while content loads. [width]/[height] are CSS
/// lengths; [circle] makes it round (an avatar), [radius] sets any other corner.
/// Put the skeletons of one loading area in an [AandiSkeletonGroup].
class AandiSkeleton extends StatelessComponent {
  const AandiSkeleton({this.width = '100%', this.height = '14px', this.radius, this.circle = false, super.key});

  final String width;
  final String height;
  final String? radius;
  final bool circle;

  @override
  Component build(BuildContext context) => span(
    classes: cls(['aandi-skeleton', circle ? 'aandi-skeleton--circle' : null]),
    attributes: {
      'aria-hidden': 'true',
      'style': 'width:$width;height:$height${radius == null ? '' : ';border-radius:$radius'}',
    },
    [],
  );
}

/// Skeletons standing in for one loading area. Screen readers hear [label]
/// once, and the group fades in only after a short delay, so a load that
/// finishes quickly shows nothing instead of a flash.
class AandiSkeletonGroup extends StatelessComponent {
  const AandiSkeletonGroup(this.children, {this.label = '불러오는 중', this.extraClasses, super.key});

  final List<Component> children;
  final String label;
  final String? extraClasses;

  @override
  Component build(BuildContext context) => div(
    classes: cls(['aandi-skeleton-group', extraClasses]),
    attributes: {'role': 'status', 'aria-label': label},
    children,
  );
}
