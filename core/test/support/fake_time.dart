import 'dart:async';
import 'dart:collection';

/// Runs [body] with timers and microtasks that only move when it says so.
void withFakeTime(void Function(FakeTime time) body) {
  final FakeTime time = FakeTime._();
  runZoned(
    () => body(time),
    zoneSpecification: ZoneSpecification(
      scheduleMicrotask: (_, _, Zone zone, void Function() task) =>
          time._microtasks.add(() => zone.run(task)),
      createTimer: (_, _, Zone zone, Duration after, void Function() run) =>
          time._start(after, periodic: false, (_) => zone.run(run)),
      createPeriodicTimer:
          (_, _, Zone zone, Duration period, void Function(Timer) run) =>
              time._start(
                period,
                periodic: true,
                (Timer timer) => zone.runUnary(run, timer),
              ),
    ),
  );
}

final class FakeTime {
  FakeTime._();

  final Queue<void Function()> _microtasks = Queue<void Function()>();
  final List<_FakeTimer> _timers = <_FakeTimer>[];
  Duration _now = Duration.zero;

  void flushMicrotasks() {
    while (_microtasks.isNotEmpty) {
      _microtasks.removeFirst()();
    }
  }

  /// Runs everything that is due within [duration], in order.
  void elapse(Duration duration) {
    final Duration end = _now + duration;
    flushMicrotasks();
    while (true) {
      _FakeTimer? next;
      for (final _FakeTimer timer in _timers) {
        if (timer.due <= end && (next == null || timer.due < next.due)) {
          next = timer;
        }
      }
      if (next == null) break;
      if (next.due > _now) _now = next.due;
      next.fire();
      flushMicrotasks();
    }
    _now = end;
  }

  Timer _start(
    Duration after,
    void Function(Timer timer) run, {
    required bool periodic,
  }) {
    final _FakeTimer timer = _FakeTimer(this, after, run, periodic);
    _timers.add(timer);
    return timer;
  }
}

final class _FakeTimer implements Timer {
  _FakeTimer(this._time, this._period, this._run, this._periodic)
    : due = _time._now + _period;

  final FakeTime _time;
  final Duration _period;
  final void Function(Timer timer) _run;
  final bool _periodic;
  Duration due;

  @override
  int tick = 0;

  void fire() {
    tick++;
    if (_periodic) {
      due += _period;
    } else {
      cancel();
    }
    _run(this);
  }

  @override
  bool get isActive => _time._timers.contains(this);

  @override
  void cancel() => _time._timers.remove(this);
}
