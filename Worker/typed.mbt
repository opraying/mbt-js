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
