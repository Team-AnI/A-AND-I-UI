import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'util.dart';

/// Which way an [AandiResizer] drags.
enum AandiResizerAxis {
  /// A vertical bar on a panel's right edge; dragging right widens the panel.
  column,

  /// A horizontal bar on a panel's top edge; dragging up makes the panel
  /// (the one below the bar) taller.
  row,
}

/// A drag handle on a panel's edge. Place it absolutely over the edge.
///
/// [axis] defaults to [AandiResizerAxis.column] (a sidebar's right edge).
/// [onResize] fires on every pointer move with the new size, so the app can
/// update a CSS variable without rebuilding; [onResizeEnd] fires once when the
/// drag (or a key press) is done, to save the value. Double-click or Enter
/// calls [onReset]. Arrow keys step by [step] px; Home/End go to [min]/[max].
///
/// After the press, moves come from `window`, not the handle: the drag keeps
/// going when the pointer crosses an iframe or an editor, or when the handle is
/// rebuilt. While dragging, `body` carries `aandi-resizing` (no text selection,
/// a fixed cursor, iframes ignore the mouse; see `bundle.css`).
class AandiResizer extends StatefulComponent {
  const AandiResizer({
    required this.value,
    required this.min,
    required this.max,
    required this.onResize,
    this.onResizeEnd,
    this.onReset,
    this.axis = AandiResizerAxis.column,
    this.label = '너비 조절',
    this.step = 16,
    super.key,
  });

  final int value;
  final int min;
  final int max;
  final void Function(int size) onResize;
  final void Function(int size)? onResizeEnd;
  final void Function()? onReset;
  final AandiResizerAxis axis;
  final String label;
  final int step;

  @override
  State<AandiResizer> createState() => _AandiResizerState();
}

class _AandiResizerState extends State<AandiResizer> {
  bool _dragging = false;
  double _start = 0;
  int _startValue = 0;
  int _current = 0;
  JSFunction? _onMove;
  JSFunction? _onUp;

  bool get _isColumn => component.axis == AandiResizerAxis.column;

  int _clamp(num v) => v.round().clamp(component.min, component.max);

  /// The pointer position, fractions kept.
  ///
  /// `package:web` types `clientX`/`clientY` as `int`, but real mice (retina
  /// screens especially) report values like `441.67`. Reading them as `int`
  /// throws once compiled to JS and the drag never starts, so read the JS
  /// number directly.
  double _coord(web.PointerEvent e) {
    final value = (e as JSObject).getProperty<JSNumber?>((_isColumn ? 'clientX' : 'clientY').toJS);
    return value?.toDartDouble ?? 0;
  }

  void _begin(web.PointerEvent e) {
    if (e.button != 0) return;
    // No text selection or focus change while dragging.
    e.preventDefault();
    _detach();
    _start = _coord(e);
    _startValue = component.value;
    _current = component.value;
    _onMove = ((web.PointerEvent move) {
      final delta = _coord(move) - _start;
      final next = _clamp(_isColumn ? _startValue + delta : _startValue - delta);
      if (next == _current) return;
      _current = next;
      component.onResize(next);
    }).toJS;
    _onUp = ((web.Event _) => _end()).toJS;
    web.window
      ..addEventListener('pointermove', _onMove)
      ..addEventListener('pointerup', _onUp)
      ..addEventListener('pointercancel', _onUp)
      ..addEventListener('blur', _onUp);
    web.document.body?.classList
      ?..add('aandi-resizing')
      ..add(_isColumn ? 'aandi-resizing--col' : 'aandi-resizing--row');
    setState(() => _dragging = true);
  }

  void _detach() {
    final move = _onMove;
    final up = _onUp;
    if (move != null) web.window.removeEventListener('pointermove', move);
    if (up != null) {
      web.window
        ..removeEventListener('pointerup', up)
        ..removeEventListener('pointercancel', up)
        ..removeEventListener('blur', up);
    }
    _onMove = null;
    _onUp = null;
    web.document.body?.classList
      ?..remove('aandi-resizing')
      ..remove('aandi-resizing--col')
      ..remove('aandi-resizing--row');
  }

  void _end() {
    if (!_dragging) return;
    _detach();
    setState(() => _dragging = false);
    // A plain click (or each half of a double-click) changes nothing.
    if (_current != _startValue) component.onResizeEnd?.call(_current);
  }

  void _onKey(web.KeyboardEvent e) {
    final key = e.key;
    if (key == 'Enter') {
      e.preventDefault();
      component.onReset?.call();
      return;
    }
    final step = component.step;
    final delta = switch (key) {
      'ArrowRight' when _isColumn => step,
      'ArrowLeft' when _isColumn => -step,
      'ArrowUp' when !_isColumn => step,
      'ArrowDown' when !_isColumn => -step,
      'Home' => component.min - component.value,
      'End' => component.max - component.value,
      _ => 0,
    };
    if (delta == 0) return;
    e.preventDefault();
    final next = _clamp(component.value + delta);
    component.onResize(next);
    component.onResizeEnd?.call(next);
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(
      classes: cls([
        'aandi-resizer',
        _isColumn ? null : 'aandi-resizer--row',
        _dragging ? 'aandi-resizer--dragging' : null,
      ]),
      attributes: {
        'role': 'separator',
        // A separator's orientation is the bar's, not the drag's.
        'aria-orientation': _isColumn ? 'vertical' : 'horizontal',
        'aria-label': component.label,
        'aria-valuemin': '${component.min}',
        'aria-valuemax': '${component.max}',
        'aria-valuenow': '${component.value}',
        'tabindex': '0',
        'title': component.label,
      },
      events: {
        // Typed casts: `(e as dynamic).key` throws once compiled to JS.
        'pointerdown': (e) => _begin(e as web.PointerEvent),
        'dblclick': (_) => component.onReset?.call(),
        'keydown': (e) => _onKey(e as web.KeyboardEvent),
      },
      const [],
    );
  }
}
