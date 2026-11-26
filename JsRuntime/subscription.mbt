///|
/// A cancellable registration (event listener, timer, …) returned by every
/// `on_<event>` helper (API_CONSISTENCY.md D6). `cancel()` is idempotent.
pub struct Subscription {
  priv cancel_fn : Ref[(() -> Unit)?]
  priv active_fn : () -> Bool
}

///|
/// Wrap a cancel action. `is_active` (optional) reports whether the
/// underlying registration is still live (defaults to "not cancelled yet").
pub fn Subscription::new(
  cancel : () -> Unit,
  is_active~ : () -> Bool = fn() { true },
) -> Subscription {
  { cancel_fn: { val: Some(cancel), }, active_fn: is_active, }
}

///|
/// Detach the registration. Safe to call more than once.
pub fn Subscription::cancel(self : Subscription) -> Unit {
  match self.cancel_fn.val {
    Some(f) => {
      self.cancel_fn.val = None
      f()
    }
    None => ()
  }
}

///|
/// `true` until `cancel()` is called or the registration ends on its own
/// (a `once` listener fired, its `AbortSignal` aborted, a one-shot timer ran).
pub fn Subscription::is_active(self : Subscription) -> Bool {
  self.cancel_fn.val is Some(_) && (self.active_fn)()
}

///|
/// Return an inert `Subscription` whose `cancel()` is a no-op and whose
/// `is_active()` is `false`.
pub fn Subscription::empty() -> Subscription {
  Subscription::new(fn() { () }, is_active=fn() { false })
}

///|
/// Combine `subs` into a single `Subscription` whose `cancel()` cancels every
/// child subscription (idempotently) and whose `is_active()` is `true` while
/// any child subscription remains active.
pub fn Subscription::combine(subs : Array[Subscription]) -> Subscription {
  let items = FixedArray::makei(subs.length(), fn(i) { subs[i] })
  Subscription::new(
    fn() {
      for s in items {
        s.cancel()
      }
    },
    is_active=fn() {
      for s in items {
        if s.is_active() {
          return true
        }
      }
      false
    },
  )
}

///|
/// Call `f` every `interval_ms` milliseconds (`setInterval`; `once=true`:
/// a single `setTimeout`) until the subscription is cancelled.
pub fn on_timeout(
  interval_ms : Int32,
  f : () -> Unit,
  once~ : Bool = false,
) -> Subscription {
  let alive : Ref[Bool] = { val: true, }
  if once {
    let id = set_timeout(
      fn() {
        if alive.val {
          alive.val = false
          f()
        }
      },
      interval_ms,
    )
    Subscription::new(
      fn() {
        alive.val = false
        clear_timeout(id)
      },
      is_active=fn() { alive.val },
    )
  } else {
    let id = set_interval(fn() { if alive.val { f() } }, interval_ms)
    Subscription::new(
      fn() {
        alive.val = false
        clear_interval(id)
      },
      is_active=fn() { alive.val },
    )
  }
}

///|
/// Coalescing main-loop waker backed by `queueMicrotask`.
/// Multiple synchronous `wake()` calls before the next microtask turn collapse
/// into a single `on_wake()` invocation; `pending` is cleared before calling
/// `on_wake()` so nested wakes re-arm cleanly.
pub struct MainLoopWaker {
  priv active : Ref[Bool]
  priv pending : Ref[Bool]
  priv on_wake : () -> Unit
}

///|
/// Create a new active `MainLoopWaker` that invokes `on_wake` on the next
/// microtask when woken.
pub fn MainLoopWaker::new(on_wake : () -> Unit) -> MainLoopWaker {
  { active: { val: true, }, pending: { val: false, }, on_wake, }
}

///|
/// Request a wakeup on the next microtask. Repeated synchronous calls before
/// the microtask runs are coalesced into a single `on_wake()` call. No-op when
/// closed.
pub fn MainLoopWaker::wake(self : MainLoopWaker) -> Unit {
  if !self.active.val || self.pending.val {
    return
  }
  self.pending.val = true
  let active = self.active
  let pending = self.pending
  let on_wake = self.on_wake
  queue_microtask(
    from_fn0(fn() {
      if active.val {
        pending.val = false
        on_wake()
      }
    }),
  )
}

///|
/// Whether this waker has not been closed yet.
pub fn MainLoopWaker::is_active(self : MainLoopWaker) -> Bool {
  self.active.val
}

///|
/// Permanently deactivate this waker and suppress any pending microtask wake.
pub fn MainLoopWaker::close(self : MainLoopWaker) -> Unit {
  self.active.val = false
  self.pending.val = false
}

///|
/// Wrap this waker as a `Subscription` whose `cancel()` calls `close()`.
pub fn MainLoopWaker::to_subscription(self : MainLoopWaker) -> Subscription {
  Subscription::new(fn() { self.close() }, is_active=fn() { self.is_active() })
}
