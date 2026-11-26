///|
/// - **Overlay**: raii-async
/// Cast a raw `fs.Stats` object (`stat_sync`, `lstat_sync`) to `Stats`.
/// Docs: https://nodejs.org/api/fs.html
pub fn[S : @JsRuntime.JsValue] Stats::from_any(value : S) -> Stats {
  @JsRuntime.from_any(value.as_any())
}

///|
/// Synchronous `fs.statSync(path)` returning typed `Stats`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/fs.html
pub fn stat_sync_typed(path : String) -> Stats raise @JsRuntime.JsError {
  stat_sync(path)
}

///|
/// Synchronous `fs.lstatSync(path)` returning typed `Stats`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/fs.html
pub fn lstat_sync_typed(path : String) -> Stats raise @JsRuntime.JsError {
  lstat_sync(path)
}

///|
/// Subscribe to `"change"` events on this `FSWatcher`. `handler` receives
/// `(event_type, filename)`. `cancel()` detaches the listener via `off`.
/// Docs: https://nodejs.org/api/fs.html
pub fn FSWatcher::on_change(
  self : FSWatcher,
  handler : (String, String?) -> Unit,
) -> @JsRuntime.Subscription {
  let listener = @JsRuntime.from_fn2(fn(
    event_type : String,
    filename : @JsRuntime.Any,
  ) {
    handler(event_type, @JsRuntime.identity_option(filename))
  })
  let raw = self.as_any()
  ignore(raw.call("on", [@JsRuntime.any("change"), listener]))
  let active : Ref[Bool] = { val: true, }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("change"), listener]))
    },
    is_active=fn() { active.val },
  )
}
