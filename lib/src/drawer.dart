import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'util.dart';

/// A panel that slides in from the left over a scrim, e.g. app navigation on
/// a phone. Tapping the scrim or pressing Esc calls [onClose].
///
/// [narrowOnly]: behave as a drawer only on narrow screens (≤720px). Wider,
/// [child] stays in the page layout as if the drawer were not there, so the
/// same component (and its state) serves both layouts.
class AandiDrawer extends StatefulComponent {
  const AandiDrawer({
    required this.open,
    required this.onClose,
    required this.child,
    required this.label,
    this.narrowOnly = false,
    super.key,
  });

  final bool open;
  final void Function() onClose;
  final Component child;

  /// Accessible name of the panel, e.g. '메뉴'.
  final String label;
  final bool narrowOnly;

  @override
  State<AandiDrawer> createState() => _AandiDrawerState();
}

class _AandiDrawerState extends State<AandiDrawer> {
  StreamSubscription<web.KeyboardEvent>? _keys;

  @override
  void initState() {
    super.initState();
    _keys = const web.EventStreamProvider<web.KeyboardEvent>('keydown').forTarget(web.document).listen((e) {
      if (component.open && e.key == 'Escape') component.onClose();
    });
  }

  @override
  void dispose() {
    _keys?.cancel();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls([
        'aandi-drawer',
        component.narrowOnly ? 'aandi-drawer--narrow' : null,
        component.open ? 'aandi-drawer--open' : null,
      ]),
      [
        div(
          classes: 'aandi-drawer__scrim',
          attributes: {'aria-hidden': 'true'},
          events: {'mousedown': (_) => component.onClose()},
          [],
        ),
        div(
          classes: 'aandi-drawer__panel',
          attributes: {
            if (component.open) ...{'role': 'dialog', 'aria-modal': 'true', 'aria-label': component.label},
          },
          [component.child],
        ),
      ],
    );
  }
}
