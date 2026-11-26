///|
/// - **Overlay**: raii-async
/// Subscribe to `open` events on this `EventSource`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventSource/open_event
pub fn EventSource::on_open(
  self : EventSource,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("open", handler)
}

///|
/// Subscribe to `message` events on this `EventSource`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventSource/message_event
pub fn EventSource::on_message(
  self : EventSource,
  handler : (@Event.MessageEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self
  .as_event_target()
  .on("message", fn(ev) { handler(@JsRuntime.from_any(ev.as_any())) })
}

///|
/// Subscribe to `error` events on this `EventSource`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventSource/error_event
pub fn EventSource::on_error(
  self : EventSource,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("error", handler)
}
