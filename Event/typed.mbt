///|
/// - **Overlay**: raii-async
/// Habit helper (API_CONSISTENCY.md D6/S5): listen for `type` with a typed
/// closure and get a `Subscription` back. `cancel()` aborts the listener's
/// private `AbortSignal` (no need to keep the closure for
/// `remove_event_listener`); `once=true` detaches after the first event.
/// The generated `add_event_listener` (raw `@JsRuntime.Any` callback) stays
/// available.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn EventTarget::on(
  self : EventTarget,
  type_ : String,
  handler : (Event) -> Unit,
  once? : Bool = false,
  capture? : Bool = false,
  passive? : Bool = false,
) -> @JsRuntime.Subscription {
  let controller = @JsRuntime.js_new(
    @JsRuntime.global_this()["AbortController"],
    [],
  )
  let signal = controller["signal"]
  let fired : Ref[Bool] = { val: false }
  let listener = @JsRuntime.from_fn1(fn(e : Event) {
    if once {
      fired.val = true
    }
    handler(e)
  })
  // addEventListener only throws for a non-callable listener, which a
  // MoonBit closure never is.
  self.add_event_listener(type_, listener, once~, capture~, passive~, signal~) catch {
    _ => ()
  }
  @JsRuntime.Subscription::new(
    fn() { ignore(controller.call("abort", [])) },
    is_active=fn() {
      let aborted : Bool = signal["aborted"].cast()
      !aborted && !fired.val
    },
  )
}
