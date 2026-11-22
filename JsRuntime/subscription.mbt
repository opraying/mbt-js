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
  is_active? : () -> Bool = fn() { true },
) -> Subscription {
  { cancel_fn: { val: Some(cancel) }, active_fn: is_active }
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
/// Call `f` every `interval_ms` milliseconds (`setInterval`; `once=true`:
/// a single `setTimeout`) until the subscription is cancelled.
pub fn on_timeout(
  interval_ms : Int,
  f : () -> Unit,
  once? : Bool = false,
) -> Subscription {
  let alive : Ref[Bool] = { val: true }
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
