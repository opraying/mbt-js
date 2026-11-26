///|
/// - **Overlay**: raii-async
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
) -> Int32 raise @JsRuntime.JsError {
  let raw = self.as_any()
  if (@JsRuntime.identity_option(raw["exitCode"]) : Int32?) is Some(code) {
    return code
  }
  let bag = @JsRuntime.Promise::with_resolvers()
  ignore(
    raw.call("once", [
      @JsRuntime.any("exit"),
      @JsRuntime.from_fn2(fn(code : @JsRuntime.Any, _sig : @JsRuntime.Any) {
        let c : Int32 = match @JsRuntime.identity_option(code) {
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
  let p : @JsRuntime.Promise[Int32] = bag["promise"].cast()
  p.wait()
}

///|
/// Execute `file` synchronously with explicit `args : ArrayView[String]` and
/// return UTF-8 stdout.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/child_process.html
pub fn exec_file_sync_args(
  file : String,
  args : ArrayView[String],
) -> String raise @JsRuntime.JsError {
  exec_file_sync(file, args=@JsRuntime.any(FixedArray::from_array(args)))
}

///|
/// Execute `file` synchronously with explicit `args : ArrayView[String]` and
/// return raw stdout `Bytes`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/child_process.html
pub fn exec_file_sync_args_bytes(
  file : String,
  args : ArrayView[String],
) -> Bytes raise @JsRuntime.JsError {
  exec_file_sync_bytes(file, args=@JsRuntime.any(FixedArray::from_array(args)))
}

///|
/// Read `child.exitCode` when the child has exited with a numeric code.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::exit_code(self : ChildProcess) -> Int32? {
  let v = self.as_any()["exitCode"]
  if @JsRuntime.js_typeof(v) == "number" {
    Some(@JsRuntime.to_int32(v))
  } else {
    None
  }
}

///|
/// Read `child.signalCode` when the child was terminated by a signal.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::signal_code(self : ChildProcess) -> String? {
  let v = self.as_any()["signalCode"]
  if @JsRuntime.js_typeof(v) == "string" {
    Some(v.cast())
  } else {
    None
  }
}

///|
/// Return whether `child.killed` is `true`.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::killed(self : ChildProcess) -> Bool {
  @JsRuntime.to_bool(self.as_any()["killed"])
}

///|
/// Return `true` when the child has neither exited nor been killed.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::is_running(self : ChildProcess) -> Bool {
  self.exit_code() is None && self.signal_code() is None && !self.killed()
}

///|
/// Send `SIGTERM` to this child process.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::terminate(
  self : ChildProcess,
) -> Bool raise @JsRuntime.JsError {
  self.kill(signal="SIGTERM")
}

///|
/// Send `SIGKILL` to this child process.
/// Docs: https://nodejs.org/api/child_process.html
pub fn ChildProcess::kill_force(
  self : ChildProcess,
) -> Bool raise @JsRuntime.JsError {
  self.kill(signal="SIGKILL")
}
