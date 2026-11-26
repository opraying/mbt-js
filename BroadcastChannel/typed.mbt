///|
/// - **Overlay**: raii-async
/// Subscribe to `message` events on this `BroadcastChannel`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BroadcastChannel/message_event
pub fn BroadcastChannel::on_message(
  self : BroadcastChannel,
  handler : (@Event.MessageEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self
  .as_event_target()
  .on("message", fn(ev) { handler(@JsRuntime.from_any(ev.as_any())) })
}

///|
/// Subscribe to `messageerror` events on this `BroadcastChannel`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BroadcastChannel/messageerror_event
pub fn BroadcastChannel::on_error(
  self : BroadcastChannel,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("messageerror", handler)
}
