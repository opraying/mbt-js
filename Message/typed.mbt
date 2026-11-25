///|
/// - **Overlay**: raii-async
/// Typed wrapper over a `MessageEvent` delivered by `MessagePort`.
/// (`Event` cannot be imported here because `Event` imports `Message`.)
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/MessageEvent
pub struct MessagePortEvent {
  priv raw : @JsRuntime.Any
}

///|
pub fn MessagePortEvent::as_any(self : MessagePortEvent) -> @JsRuntime.Any {
  self.raw
}

///|
pub impl @JsRuntime.JsValue for MessagePortEvent with as_any(
  self : MessagePortEvent,
) {
  self.raw
}

///|
pub fn MessagePortEvent::data(self : MessagePortEvent) -> @JsRuntime.Any {
  self.raw.get_prop("data")
}

///|
pub fn MessagePortEvent::origin(self : MessagePortEvent) -> String {
  match @JsRuntime.identity_option(self.raw.get_prop("origin")) {
    Some(s) => s
    None => ""
  }
}

///|
pub fn MessagePortEvent::last_event_id(self : MessagePortEvent) -> String {
  match @JsRuntime.identity_option(self.raw.get_prop("lastEventId")) {
    Some(s) => s
    None => ""
  }
}

///|
/// Subscribe to `message` events on this `MessagePort` (`start()` is called
/// automatically so queued messages flow).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/MessagePort/message_event
pub fn MessagePort::on_message(
  self : MessagePort,
  handler : (MessagePortEvent) -> Unit,
) -> @JsRuntime.Subscription {
  let controller = @JsRuntime.js_new(
    @JsRuntime.global_this()["AbortController"],
    [],
  )
  let signal = controller["signal"]
  let opts = @JsRuntime.from_entries([("signal", signal)])
  let listener = @JsRuntime.from_fn1(fn(raw : @JsRuntime.Any) {
    handler({ raw, })
  })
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
  handler : (MessagePortEvent) -> Unit,
) -> @JsRuntime.Subscription {
  let controller = @JsRuntime.js_new(
    @JsRuntime.global_this()["AbortController"],
    [],
  )
  let signal = controller["signal"]
  let opts = @JsRuntime.from_entries([("signal", signal)])
  let listener = @JsRuntime.from_fn1(fn(raw : @JsRuntime.Any) {
    handler({ raw, })
  })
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
