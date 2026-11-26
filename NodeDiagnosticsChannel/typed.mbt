///|
/// - **Overlay**: raii-async
/// Subscribe to `name` with a typed `(message, channel_name) -> Unit` handler,
/// returning a cancellable `@JsRuntime.Subscription`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/diagnostics_channel.html#diagnostics_channelsubscribename-onmessage
pub fn subscribe_typed(
  name : String,
  handler : (@JsRuntime.Any, String) -> Unit,
) -> @JsRuntime.Subscription raise @JsRuntime.JsError {
  let listener = @JsRuntime.from_fn2(handler)
  subscribe(name, listener)
  let active : Ref[Bool] = { val: true, }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(unsubscribe(name, listener) catch { _ => false })
    },
    is_active=fn() { active.val },
  )
}

///|
/// Subscribe to this `DiagnosticsChannel` with a typed `(message, channel_name) -> Unit` handler,
/// returning a cancellable `@JsRuntime.Subscription`.
/// Docs: https://nodejs.org/api/diagnostics_channel.html#channelsubscribeonmessage
pub fn DiagnosticsChannel::subscribe_typed(
  self : DiagnosticsChannel,
  handler : (@JsRuntime.Any, String) -> Unit,
) -> @JsRuntime.Subscription raise @JsRuntime.JsError {
  let listener = @JsRuntime.from_fn2(handler)
  self.subscribe(listener)
  let active : Ref[Bool] = { val: true, }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(self.unsubscribe(listener) catch { _ => false })
    },
    is_active=fn() { active.val },
  )
}
