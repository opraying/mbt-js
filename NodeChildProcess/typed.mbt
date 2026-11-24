///|
/// Spawn a child process with explicit `args : ArrayView[String]` and optional
/// `cwd` / `env` (`ArrayView[(String, String)]`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/child_process.html
pub fn spawn_args(
  command : String,
  args : ArrayView[String],
  cwd? : String,
  env? : ArrayView[(String, String)],
) -> ChildProcess raise @JsRuntime.JsError {
  let opts = @JsRuntime.new_object()
  if cwd is Some(dir) {
    opts["cwd"] = @JsRuntime.any(dir)
  }
  if env is Some(pairs) {
    let env_obj = @JsRuntime.new_object()
    for kv in pairs {
      env_obj.set_prop_safe(kv.0, @JsRuntime.any(kv.1))
    }
    opts["env"] = env_obj
  }
  spawn(
    command,
    args=@JsRuntime.any(FixedArray::from_array(args)),
    options=opts,
  )
}

///|
/// Await the child process `"exit"` event and return its exit code (`0` when
/// terminated by signal without a numeric code).
/// Docs: https://nodejs.org/api/child_process.html
pub async fn ChildProcess::wait_exit(
  self : ChildProcess,
) -> Int raise @JsRuntime.JsError {
  let raw = self.as_any()
  if (@JsRuntime.identity_option(raw["exitCode"]) : Int?) is Some(code) {
    return code
  }
  let bag = @JsRuntime.Promise::with_resolvers()
  ignore(
    raw.call("once", [
      @JsRuntime.any("exit"),
      @JsRuntime.from_fn2(fn(code : @JsRuntime.Any, _sig : @JsRuntime.Any) {
        let c : Int = match @JsRuntime.identity_option(code) {
          Some(n) => n
          None => 0
        }
        ignore(bag["resolve"].invoke([@JsRuntime.any(c)]))
      }),
    ]),
  )
  ignore(
    raw.call("once", [
      @JsRuntime.any("error"),
      @JsRuntime.from_fn1(fn(err : @JsRuntime.Any) {
        ignore(bag["reject"].invoke([err]))
      }),
    ]),
  )
  let p : @JsRuntime.Promise[Int] = bag["promise"].cast()
  p.wait()
}
