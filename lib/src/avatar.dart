import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'util.dart';

enum AandiAvatarSize { xs, sm, md, lg, xl }

/// A person: their initial on a color. Pass [seed] (a stable id: the same
/// person always gets the same of the six presence colors), a [colorIndex]
/// (1–6), or a raw [color] as a last resort.
class AandiAvatar extends StatelessComponent {
  const AandiAvatar({
    required this.name,
    this.seed,
    this.color,
    this.colorIndex,
    this.size = AandiAvatarSize.md,
    this.ring = false,
    super.key,
  });

  final String name;
  final String? seed;
  final String? color;
  final int? colorIndex;
  final AandiAvatarSize size;
  final bool ring;

  @override
  Component build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.substring(0, 1);
    final index = colorIndex ?? (seed == null ? null : presenceIndex(seed!));
    return span(
      classes: cls([
        'aandi-avatar',
        switch (size) {
          AandiAvatarSize.xs => 'aandi-avatar--xs',
          AandiAvatarSize.sm => 'aandi-avatar--sm',
          AandiAvatarSize.md => null,
          AandiAvatarSize.lg => 'aandi-avatar--lg',
          AandiAvatarSize.xl => 'aandi-avatar--xl',
        },
        ring ? 'aandi-avatar--ring' : null,
      ]),
      attributes: {
        'title': name,
        if (index != null) 'data-color': '${((index - 1) % 6) + 1}',
        if (index == null && color != null) 'style': 'background:$color;color:#fff',
      },
      [Component.text(initial)],
    );
  }
}

/// The presence color (1–6) for a stable id, the same everywhere.
int presenceIndex(String seed) {
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h % 6 + 1;
}

/// Overlapping avatars with a "+N" at the end.
class AandiAvatarStack extends StatelessComponent {
  const AandiAvatarStack({required this.people, this.max = 3, this.size = AandiAvatarSize.sm, super.key});

  /// (name, seed) pairs; the seed picks the color (see [AandiAvatar.seed]).
  final List<(String, String)> people;
  final int max;
  final AandiAvatarSize size;

  @override
  Component build(BuildContext context) {
    final shown = people.take(max).toList();
    final more = people.length - shown.length;
    return span(classes: 'aandi-avatar-stack', [
      for (final (name, seed) in shown) AandiAvatar(name: name, seed: seed, size: size),
      if (more > 0)
        span(
          classes: cls([
            'aandi-avatar',
            'aandi-avatar--more',
            switch (size) {
              AandiAvatarSize.xs => 'aandi-avatar--xs',
              AandiAvatarSize.sm => 'aandi-avatar--sm',
              AandiAvatarSize.md => null,
              AandiAvatarSize.lg => 'aandi-avatar--lg',
              AandiAvatarSize.xl => 'aandi-avatar--xl',
            },
          ]),
          [Component.text('+$more')],
        ),
    ]);
  }
}
