import 'dart:async';

/// One cancellable wait between successive location samples.
class LocationPoll {
  Timer? _timer;
  Completer<bool>? _pending;
  bool _cancelled = false;

  Future<bool> wait(Duration interval) {
    if (_cancelled) return Future.value(false);
    if (_pending != null) return _pending!.future;
    _pending = Completer<bool>();
    _timer = Timer(interval, () {
      _pending!.complete(true);
      _pending = null;
    });
    return _pending!.future;
  }

  void cancel() {
    _cancelled = true;
    _timer?.cancel();
    _pending?.complete(false);
    _pending = null;
  }
}
