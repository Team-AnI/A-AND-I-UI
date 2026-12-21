import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';
import 'status.dart';
import 'util.dart';

/// One toast message. [tone]: neutral, success, danger or brand (info).
class AandiToastMessage {
  const AandiToastMessage(this.title, {this.description, this.tone = AandiTone.neutral, this.icon});

  final String title;
  final String? description;
  final AandiTone tone;

  /// A&I icon name; defaults to the tone's status icon.
  final String? icon;
}

/// Shows toasts in an [AandiToaster]. One at a time: a new one replaces the
/// old. Each closes by itself after [duration].
class AandiToasts {
  AandiToasts({this.duration = const Duration(seconds: 5)});

  final Duration duration;
  final _listeners = <void Function()>{};
  AandiToastMessage? _current;
  Timer? _timer;
  int _seq = 0;

  AandiToastMessage? get current => _current;

  /// Changes on every [show], so the toast re-enters even with the same text.
  int get sequence => _seq;

  void show(AandiToastMessage message) {
    _timer?.cancel();
    _current = message;
    _seq++;
    _timer = Timer(duration, dismiss);
    _notify();
  }

  void success(String title, {String? description}) =>
      show(AandiToastMessage(title, description: description, tone: AandiTone.success));

  void error(String title, {String? description}) =>
      show(AandiToastMessage(title, description: description, tone: AandiTone.danger));

  void dismiss() {
    _timer?.cancel();
    if (_current == null) return;
    _current = null;
    _notify();
  }

  void addListener(void Function() l) => _listeners.add(l);
  void removeListener(void Function() l) => _listeners.remove(l);
  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }
}

/// Draws the toast of [toasts] at the bottom of the screen. Put one near the
/// app root.
class AandiToaster extends StatefulComponent {
  const AandiToaster({required this.toasts, super.key});

  final AandiToasts toasts;

  @override
  State<AandiToaster> createState() => _AandiToasterState();
}

class _AandiToasterState extends State<AandiToaster> {
  @override
  void initState() {
    super.initState();
    component.toasts.addListener(_changed);
  }

  @override
  void dispose() {
    component.toasts.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Component build(BuildContext context) {
    final t = component.toasts;
    final m = t.current;
    return div(
      classes: 'aandi-root aandi-toaster',
      attributes: {'aria-live': 'polite'},
      [
        if (m != null)
          AandiToast(key: ValueKey(t.sequence), message: m, durationMs: t.duration.inMilliseconds, onClose: t.dismiss),
      ],
    );
  }
}

/// The toast markup. Usually drawn by [AandiToaster].
class AandiToast extends StatelessComponent {
  const AandiToast({required this.message, this.onClose, this.durationMs, super.key});

  final AandiToastMessage message;
  final void Function()? onClose;

  /// Shows the shrinking timer line when set.
  final int? durationMs;

  @override
  Component build(BuildContext context) {
    final icon =
        message.icon ??
        switch (message.tone) {
          AandiTone.success => 'success',
          AandiTone.danger => 'error',
          AandiTone.warning => 'warning',
          _ => 'info',
        };
    final tone = switch (message.tone) {
      AandiTone.success => 'aandi-toast--success',
      AandiTone.danger => 'aandi-toast--danger',
      AandiTone.brand => 'aandi-toast--info',
      _ => null,
    };
    return div(
      classes: cls(['aandi-toast', tone]),
      attributes: {'role': message.tone == AandiTone.danger ? 'alert' : 'status'},
      [
        AandiIcon(icon),
        div(classes: 'aandi-toast__body', [
          span(classes: 'aandi-toast__title', [Component.text(message.title)]),
          if (message.description != null) span(classes: 'aandi-toast__desc', [Component.text(message.description!)]),
        ]),
        if (onClose != null)
          button(
            classes: 'aandi-toast__close',
            attributes: {'type': 'button', 'aria-label': '닫기'},
            onClick: onClose,
            [AandiIcon('x')],
          ),
        if (durationMs != null)
          span(classes: 'aandi-toast__progress', attributes: {'style': '--aandi-toast-ms: ${durationMs}ms'}, []),
      ],
    );
  }
}
