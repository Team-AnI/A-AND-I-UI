import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'util.dart';

enum AandiIconSize { xs, sm, md, lg }

/// A Lucide icon from the A&I set, drawn by `bundle.css` as a CSS mask in the
/// current text color. [name] is the A&I short name (see the Icons page),
/// e.g. `search`, `folder`, `file-text`, `more`, `trash`.
class AandiIcon extends StatelessComponent {
  const AandiIcon(this.name, {this.size = AandiIconSize.md, this.spin = false, this.extraClasses, super.key});

  final String name;
  final AandiIconSize size;
  final bool spin;
  final String? extraClasses;

  @override
  Component build(BuildContext context) {
    return span(
      classes: cls([
        'aandi-i',
        'aandi-i--$name',
        switch (size) {
          AandiIconSize.xs => 'aandi-i--xs',
          AandiIconSize.sm => 'aandi-i--sm',
          AandiIconSize.md => null,
          AandiIconSize.lg => 'aandi-i--lg',
        },
        spin ? 'aandi-i--spin' : null,
        extraClasses,
      ]),
      attributes: {'aria-hidden': 'true'},
      [],
    );
  }
}
