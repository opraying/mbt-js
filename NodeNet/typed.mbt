///|
/// Subscribe to `"connection"` events on this `NetServer` with a typed
/// `(Socket) -> Unit` handler. `cancel()` detaches via `off`.
/// Docs: https://nodejs.org/api/net.html
pub fn NetServer::on_connection(
  self : NetServer,
  handler : (Socket) -> Unit,
) -> @JsRuntime.Subscription {
  let listener = @JsRuntime.from_fn1(handler)
  let raw = self.as_any()
  ignore(raw.call("on", [@JsRuntime.any("connection"), listener]))
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("connection"), listener]))
    },
    is_active=fn() { active.val },
  )
}
