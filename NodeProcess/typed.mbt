///|
/// - **Overlay**: builder-values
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
    let proc = match @JsRuntime.builtin_module("node:process") {
      Some(m) => m
      None => @JsRuntime.global_this()["process"]
    }
    proc["hrtime"].call("bigint", [])
  }).cast()
}

///|
/// Read an environment variable from `process.env`, returning `default` when
/// the variable is unset.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn env_or(key : String, default : String) -> String raise @JsRuntime.JsError {
  match get_env(key) {
    Some(v) => v
    None => default
  }
}

///|
/// Return `true` when `key` is set in `process.env`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn has_env(key : String) -> Bool raise @JsRuntime.JsError {
  get_env(key) is Some(_)
}

///|
/// All own enumerable variable names in `process.env`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn env_keys() -> Array[String] raise @JsRuntime.JsError {
  @JsRuntime.object_keys(env())
}

///|
/// Slice view over `process.argv`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn args_view() -> ArrayView[String] raise @JsRuntime.JsError {
  argv()[:]
}

///|
/// Script arguments from `process.argv` after the runtime executable and entry
/// script (`argv[2:]`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn user_args() -> Array[String] raise @JsRuntime.JsError {
  let a = argv()
  if a.length() <= 2 {
    []
  } else {
    a[2:].to_owned()
  }
}

///|
/// Read `process.pid`, returning `default` if `NodeProcess` is unavailable.
/// Docs: https://nodejs.org/api/process.html
pub fn pid_or(default : Int) -> Int {
  try {
    pid()
  } catch {
    _ => default
  }
}

///|
/// Read `process.cwd()`, returning `None` if unavailable or throwing.
/// Docs: https://nodejs.org/api/process.html
pub fn cwd_safe() -> String? {
  try {
    Some(cwd())
  } catch {
    _ => None
  }
}

///|
/// Read `process.exitCode` as an `Int?` when it is set to a numeric code.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn exit_code_int() -> Int? raise @JsRuntime.JsError {
  match exit_code() {
    Some(v) =>
      if @JsRuntime.js_typeof(v) == "number" {
        Some(@JsRuntime.to_int32(v))
      } else {
        None
      }
    None => None
  }
}

///|
/// Set `process.exitCode` to `code`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn set_exit_code(code : Int) -> Unit raise @JsRuntime.JsError {
  ignore(pid())
  @JsRuntime.global_this()["process"].set_prop_safe(
    "exitCode",
    @JsRuntime.any(code),
  )
}

///|
/// Read `process.versions.node` if present.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn node_version() -> String? raise @JsRuntime.JsError {
  @JsRuntime.identity_option(versions()["node"])
}

///|
/// Return `true` when `process.platform == "win32"` (or `false` if unavailable).
/// Docs: https://nodejs.org/api/process.html
pub fn is_windows() -> Bool {
  try {
    platform() == "win32"
  } catch {
    _ => false
  }
}

///|
/// Schedule `callback` on Node's next-tick queue (`process.nextTick`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/process.html
pub fn next_tick_fn(callback : () -> Unit) -> Unit raise @JsRuntime.JsError {
  next_tick(@JsRuntime.from_fn0(callback))
}
