import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'util.dart';

/// A vertical drag handle on the right edge of a panel (a sidebar): dragging
/// right widens the panel. Place it absolutely over the panel's edge.
///
/// [onResize] fires on every pointer move with the new width, so the app can
/// update a CSS variable without rebuilding; [onResizeEnd] fires once when the
/// drag (or a key press) is done, to save the value. Double-click or Enter
/// calls [onReset]. Arrow keys step by [step] px; Home/End go to [min]/[max].
class AandiResizer extends StatefulComponent {
  const AandiResizer({
    required this.value,
    required this.min,
    required this.max,
    required this.onResize,
    this.onResizeEnd,
    this.onReset,
    this.label = '너비 조절',
    this.step = 16,
    super.key,
  });

  final int value;
  final int min;
  final int max;
  final void Function(int width) onResize;
  final void Function(int width)? onResizeEnd;
  final void Function()? onReset;
  final String label;
  final int step;

  @override
  State<AandiResizer> createState() => _AandiResizerState();
}

class _AandiResizerState extends State<AandiResizer> {
  bool _dragging = false;
  double _startX = 0;
  int _startValue = 0;
  int _current = 0;

  int _clamp(num v) => v.round().clamp(component.min, component.max);

  void _end() {
    if (!_dragging) return;
    setState(() => _dragging = false);
    // A plain click (or each half of a double-click) changes nothing.
    if (_current != _startValue) component.onResizeEnd?.call(_current);
  }

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls(['aandi-resizer', _dragging ? 'aandi-resizer--dragging' : null]),
      attributes: {
        'role': 'separator',
        'aria-orientation': 'vertical',
        'aria-label': component.label,
        'aria-valuemin': '${component.min}',
        'aria-valuemax': '${component.max}',
        'aria-valuenow': '${component.value}',
        'tabindex': '0',
        'title': component.label,
      },
      events: {
        'pointerdown': (e) {
          final p = e as web.PointerEvent;
          if (p.button != 0) return;
          // No text selection while dragging; keep getting moves outside.
          p.preventDefault();
          (p.currentTarget as web.Element).setPointerCapture(p.pointerId);
          _startX = p.clientX.toDouble();
          _startValue = component.value;
          _current = component.value;
          setState(() => _dragging = true);
        },
        'pointermove': (e) {
          if (!_dragging) return;
          final next = _clamp(_startValue + (e as web.PointerEvent).clientX - _startX);
          if (next == _current) return;
          _current = next;
          component.onResize(next);
        },
        'pointerup': (_) => _end(),
        'pointercancel': (_) => _end(),
        'lostpointercapture': (_) => _end(),
        'dblclick': (_) => component.onReset?.call(),
        'keydown': (e) {
          // A typed cast: `(e as dynamic).key` throws once compiled to JS.
          final key = (e as web.KeyboardEvent).key;
          if (key == 'Enter') {
            e.preventDefault();
            component.onReset?.call();
            return;
          }
          final delta = switch (key) {
            'ArrowLeft' => -component.step,
            'ArrowRight' => component.step,
            'Home' => component.min - component.value,
            'End' => component.max - component.value,
            _ => 0,
          };
          if (delta == 0) return;
          e.preventDefault();
          final next = _clamp(component.value + delta);
          component.onResize(next);
          component.onResizeEnd?.call(next);
        },
      },
      [],
    );
  }
}
