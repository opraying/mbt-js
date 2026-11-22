///|
/// Read an environment variable from `process.env`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn get_env(key : String) -> String? raise @JsRuntime.JsError {
  let e = env()
  @JsRuntime.identity_option(e[key])
}

///|
/// Set an environment variable on `process.env`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn set_env(key : String, value : String) -> Unit raise @JsRuntime.JsError {
  let e = env()
  e[key] = @JsRuntime.any(value)
}

///|
/// High-resolution monotonic time in nanoseconds (`process.hrtime.bigint()`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn hrtime_bigint() -> BigInt raise @JsRuntime.JsError {
  ignore(cwd())
  @JsRuntime.try_sync(fn() {
    @JsRuntime.global_this()["process"]["hrtime"].call("bigint", [])
  }).cast()
}
