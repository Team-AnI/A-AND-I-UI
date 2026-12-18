import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'util.dart';

enum AandiAvatarSize { xs, sm, md, lg, xl }

/// A person: their initial on a color. Pass [colorIndex] (1–6, the design
/// system's presence colors) or a [color] the server assigned.
class AandiAvatar extends StatelessComponent {
  const AandiAvatar({
    required this.name,
    this.color,
    this.colorIndex,
    this.size = AandiAvatarSize.md,
    this.ring = false,
    super.key,
  });

  final String name;
  final String? color;
  final int? colorIndex;
  final AandiAvatarSize size;
  final bool ring;

  @override
  Component build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.substring(0, 1);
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
        if (colorIndex != null) 'data-color': '${((colorIndex! - 1) % 6) + 1}',
        if (colorIndex == null && color != null) 'style': 'background:$color;color:#fff',
      },
      [Component.text(initial)],
    );
  }
}
