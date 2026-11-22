///|
async test "navigator.locks skipped when missing" {
  let nav = @JsRuntime.global_this().get("navigator")
  if @JsRuntime.is_undefined(nav) || @JsRuntime.is_undefined(nav.get("locks")) {
    ()
  } else {
    ignore(@LockManager.query())
    try {
      ignore(
        @LockManager.request(
          "mbt-js-lock",
          @JsRuntime.from_fn1(fn(_lock : @JsRuntime.Any) { () }),
        ),
      )
    } catch {
      _ => ()
    }
    let _lock : @LockManager.Lock? = None
  }
}
