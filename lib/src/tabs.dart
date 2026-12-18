import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'util.dart';

enum AandiTabsStyle { underline, segmented, pill }

/// Tabs. [counts] adds a small count after a label when non-null.
class AandiTabs extends StatelessComponent {
  const AandiTabs({
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.counts,
    this.style = AandiTabsStyle.underline,
    this.round = false,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final void Function(int index) onSelect;
  final List<int?>? counts;
  final AandiTabsStyle style;
  final bool round;

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls([
        'aandi-tabs',
        switch (style) {
          AandiTabsStyle.underline => null,
          AandiTabsStyle.segmented => 'aandi-tabs--segmented',
          AandiTabsStyle.pill => 'aandi-tabs--pill',
        },
        round ? 'aandi-tabs--round' : null,
      ]),
      attributes: {'role': 'tablist'},
      [
        for (var i = 0; i < labels.length; i++)
          button(
            classes: 'aandi-tab',
            attributes: {'type': 'button', 'role': 'tab', 'aria-selected': '${i == selected}'},
            onClick: () => onSelect(i),
            [
              Component.text(labels[i]),
              if (counts != null && i < counts!.length && counts![i] != null)
                span(classes: 'aandi-tab__count', [Component.text('${counts![i]}')]),
            ],
          ),
      ],
    );
  }
}
