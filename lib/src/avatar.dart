import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'util.dart';

/// xxl (96px) is for call tiles (the huddle screen).
enum AandiAvatarSize { xs, sm, md, lg, xl, xxl }

/// The dot at the avatar's corner: online (green), away (amber), offline (gray).
enum AandiPresence { online, away, offline }

/// A person: their photo ([image]) or their initial on a color. Pass [seed]
/// (a stable id: the same person always gets the same of the six presence
/// colors), a [colorIndex] (1–6), or a raw [color] as a last resort. The color
/// stays behind the photo while it loads.
class AandiAvatar extends StatelessComponent {
  const AandiAvatar({
    required this.name,
    this.seed,
    this.color,
    this.colorIndex,
    this.size = AandiAvatarSize.md,
    this.ring = false,
    this.presence,
    this.image,
    super.key,
  });

  final String name;

  /// Photo URL (http or https). Null, empty or anything else shows the initial.
  final String? image;
  final String? seed;
  final String? color;
  final int? colorIndex;
  final AandiAvatarSize size;
  final bool ring;

  /// Status dot; null shows none.
  final AandiPresence? presence;

  @override
  Component build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.substring(0, 1);
    final index = colorIndex ?? (seed == null ? null : presenceIndex(seed!));
    final photo = image != null && (image!.startsWith('https://') || image!.startsWith('http://')) ? image : null;
    return span(
      classes: cls([
        'aandi-avatar',
        switch (size) {
          AandiAvatarSize.xs => 'aandi-avatar--xs',
          AandiAvatarSize.sm => 'aandi-avatar--sm',
          AandiAvatarSize.md => null,
          AandiAvatarSize.lg => 'aandi-avatar--lg',
          AandiAvatarSize.xl => 'aandi-avatar--xl',
          AandiAvatarSize.xxl => 'aandi-avatar--xxl',
        },
        ring ? 'aandi-avatar--ring' : null,
      ]),
      attributes: {
        'title': name,
        if (index != null) 'data-color': '${((index - 1) % 6) + 1}',
        if (index == null && color != null) 'style': 'background:$color;color:#fff',
      },
      [
        if (photo != null)
          img(
            src: photo,
            alt: '',
            attributes: {'referrerpolicy': 'no-referrer', 'loading': 'lazy', 'decoding': 'async'},
          )
        else
          Component.text(initial),
        if (presence != null)
          span(
            classes: cls([
              'aandi-avatar__status',
              switch (presence!) {
                AandiPresence.online => null,
                AandiPresence.away => 'aandi-avatar__status--away',
                AandiPresence.offline => 'aandi-avatar__status--off',
              },
            ]),
            attributes: {
              'role': 'img',
              'aria-label': switch (presence!) {
                AandiPresence.online => '접속 중',
                AandiPresence.away => '자리 비움',
                AandiPresence.offline => '오프라인',
              },
            },
            [],
          ),
      ],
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
  const AandiAvatarStack({
    required this.people,
    this.images = const {},
    this.max = 3,
    this.size = AandiAvatarSize.sm,
    super.key,
  });

  /// (name, seed) pairs; the seed picks the color (see [AandiAvatar.seed]).
  final List<(String, String)> people;

  /// Photo URLs by seed (see [AandiAvatar.image]).
  final Map<String, String> images;
  final int max;
  final AandiAvatarSize size;

  @override
  Component build(BuildContext context) {
    final shown = people.take(max).toList();
    final more = people.length - shown.length;
    return span(classes: 'aandi-avatar-stack', [
      for (final (name, seed) in shown) AandiAvatar(name: name, seed: seed, image: images[seed], size: size),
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
              AandiAvatarSize.xxl => 'aandi-avatar--xxl',
            },
          ]),
          [Component.text('+$more')],
        ),
    ]);
  }
}
