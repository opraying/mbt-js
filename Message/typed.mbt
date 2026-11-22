///|
/// Subscribe to `message` events on this `MessagePort` (`start()` is called
/// automatically so queued messages flow). `Event` cannot be imported here
/// because `Event` imports `Message`, so the handler receives the raw
/// `MessageEvent` (`@JsRuntime.Any`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/MessagePort/message_event
pub fn MessagePort::on_message(
  self : MessagePort,
  handler : (@JsRuntime.Any) -> Unit,
) -> @JsRuntime.Subscription {
  let controller = @JsRuntime.js_new(
    @JsRuntime.global_this()["AbortController"],
    [],
  )
  let signal = controller["signal"]
  let opts = @JsRuntime.from_entries([("signal", signal)])
  let listener = @JsRuntime.from_fn1(handler)
  ignore(
    self.as_any().call("addEventListener", [
      @JsRuntime.any("message"),
      listener,
      opts,
    ]),
  )
  try {
    self.start()
  } catch {
    _ => ()
  }
  @JsRuntime.Subscription::new(
    fn() { ignore(controller.call("abort", [])) },
    is_active=fn() {
      let aborted : Bool = signal["aborted"].cast()
      !aborted
    },
  )
}

///|
/// Subscribe to `messageerror` events on this `MessagePort`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/MessagePort/messageerror_event
pub fn MessagePort::on_error(
  self : MessagePort,
  handler : (@JsRuntime.Any) -> Unit,
) -> @JsRuntime.Subscription {
  let controller = @JsRuntime.js_new(
    @JsRuntime.global_this()["AbortController"],
    [],
  )
  let signal = controller["signal"]
  let opts = @JsRuntime.from_entries([("signal", signal)])
  let listener = @JsRuntime.from_fn1(handler)
  ignore(
    self.as_any().call("addEventListener", [
      @JsRuntime.any("messageerror"),
      listener,
      opts,
    ]),
  )
  @JsRuntime.Subscription::new(
    fn() { ignore(controller.call("abort", [])) },
    is_active=fn() {
      let aborted : Bool = signal["aborted"].cast()
      !aborted
    },
  )
}
