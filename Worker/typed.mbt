///|
/// - **Overlay**: raii-async
/// Subscribe to `message` events on this `Worker`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worker/message_event
pub fn Worker::on_message(
  self : Worker,
  handler : (@Event.MessageEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self
  .as_event_target()
  .on("message", fn(ev) { handler(@JsRuntime.from_any(ev.as_any())) })
}

///|
/// Subscribe to `error` events on this `Worker`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worker/error_event
pub fn Worker::on_error(
  self : Worker,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("error", handler)
}

///|
/// Subscribe to `messageerror` events on this `Worker`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worker/messageerror_event
pub fn Worker::on_message_error(
  self : Worker,
  handler : (@Event.MessageEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self
  .as_event_target()
  .on("messageerror", fn(ev) { handler(@JsRuntime.from_any(ev.as_any())) })
}

///|
/// Post a UTF-8 `String` message to this `Worker`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worker/postMessage
pub fn Worker::post_text(
  self : Worker,
  text : String,
) -> Unit raise @JsRuntime.JsError {
  self.post_message_with_options(@JsRuntime.any(text))
}

///|
/// Post a `Bytes` (`Uint8Array`) message to this `Worker`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worker/postMessage
pub fn Worker::post_bytes(
  self : Worker,
  bytes : Bytes,
) -> Unit raise @JsRuntime.JsError {
  self.post_message_with_options(@JsRuntime.bytes_to_uint8_array(bytes))
}
