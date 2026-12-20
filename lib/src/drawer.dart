import 'dart:async';
import 'dart:js_interop';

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

/// Must match the breakpoint of `.aandi-drawer--narrow` in bundle.css.
const _narrowMedia = '(max-width: 720px)';

class _AandiDrawerState extends State<AandiDrawer> {
  StreamSubscription<web.KeyboardEvent>? _keys;
  StreamSubscription<web.Event>? _media;
  final _narrow = web.window.matchMedia(_narrowMedia);

  /// Focus before opening, given back on close.
  web.HTMLElement? _returnFocus;
  final _id = 'aandi-drawer-${_seq++}';
  static var _seq = 0;

  /// Acting as a drawer right now (not stepped aside on a wide screen).
  bool get _active => component.open && (!component.narrowOnly || _narrow.matches);

  @override
  void initState() {
    super.initState();
    _keys = const web.EventStreamProvider<web.KeyboardEvent>('keydown').forTarget(web.document).listen((e) {
      if (_active && e.key == 'Escape' && !e.defaultPrevented) component.onClose();
    });
    // Widened past the breakpoint while open: there is no drawer any more.
    _media = const web.EventStreamProvider<web.Event>('change').forTarget(_narrow).listen((_) {
      if (!component.narrowOnly || !component.open) return;
      if (_narrow.matches) {
        setState(() {}); // back to a drawer: dialog roles again
      } else {
        component.onClose();
      }
    });
  }

  @override
  void didUpdateComponent(AandiDrawer oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.open == oldComponent.open) return;
    if (component.open) {
      final active = web.document.activeElement;
      _returnFocus = active != null && active.isA<web.HTMLElement>() ? active as web.HTMLElement : null;
      // After this build has reached the DOM.
      Timer.run(() {
        final panel = web.document.getElementById(_id);
        if (_active && panel != null && panel.isA<web.HTMLElement>()) (panel as web.HTMLElement).focus();
      });
    } else {
      final back = _returnFocus;
      _returnFocus = null;
      if (back != null && back.isConnected) Timer.run(() => back.focus());
    }
  }

  @override
  void dispose() {
    _keys?.cancel();
    _media?.cancel();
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
            'id': _id,
            if (_active) ...{'role': 'dialog', 'aria-modal': 'true', 'aria-label': component.label, 'tabindex': '-1'},
          },
          [component.child],
        ),
      ],
    );
  }
}
