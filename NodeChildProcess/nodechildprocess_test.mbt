///|
test "exec_sync true and utf8 output" {
  let out = @NodeChildProcess.exec_sync("true")
  assert_eq(out, "")
  let echo_s = @NodeChildProcess.exec_sync("node -e \"process.stdout.write('hi-exec')\"")
  assert_eq(echo_s, "hi-exec")
  assert_true(echo_s.contains("exec"))
  let echo_b = @NodeChildProcess.exec_sync_bytes("node -e \"process.stdout.write('hi-exec')\"")
  assert_eq(echo_b, b"hi-exec")
}

///|
test "spawn_sync true" {
  ignore(@NodeChildProcess.spawn_sync("true"))
}

///|
test "spawn true" {
  ignore(@NodeChildProcess.spawn("true"))
  ignore(@NodeChildProcess.spawn("true", args=@JsRuntime.json_parse("[]")))
  let child = @NodeChildProcess.spawn(
    "true",
    args=@JsRuntime.json_parse("[]"),
    options=@JsRuntime.json_parse("{\"stdio\":\"ignore\"}"),
  )
  child.unref()
  ignore(child.pid())
  ignore(child.stdout())
  ignore(child.stderr())
  ignore(child.stdio())
  ignore(child.kill())
}

///|
test "execFileSync true and utf8 output" {
  assert_eq(@NodeChildProcess.exec_file_sync("true"), "")
  let out = @NodeChildProcess.exec_file_sync(
    "node",
    args=@JsRuntime.json_parse("[\"-e\",\"process.stdout.write('hi-ef')\"]"),
  )
  assert_eq(out, "hi-ef")
  assert_true(out.contains("ef"))
  let out_b = @NodeChildProcess.exec_file_sync_bytes(
    "node",
    args=@JsRuntime.json_parse("[\"-e\",\"process.stdout.write('hi-ef')\"]"),
  )
  assert_eq(out_b, b"hi-ef")
}

///|
async test "exec true" {
  ignore(@NodeChildProcess.exec("true"))
  ignore(@NodeChildProcess.exec_file("true"))
}

///|
async test "spawn_args and wait_exit" {
  let child = @NodeChildProcess.spawn_args(
    "node",
    ["-e", "process.exit(0)"],
  )
  ignore(child.stdin())
  assert_eq(child.wait_exit(), 0)
  assert_eq(child.exit_code(), Some(0))
  assert_eq(child.signal_code(), None)
  assert_false(child.is_running())
}

///|
test "exec_file_sync_args and bytes" {
  let s = @NodeChildProcess.exec_file_sync_args(
    "node",
    ["-e", "process.stdout.write('args-ok')"],
  )
  assert_eq(s, "args-ok")
  let b = @NodeChildProcess.exec_file_sync_args_bytes(
    "node",
    ["-e", "process.stdout.write('args-bytes')"],
  )
  assert_eq(b, b"args-bytes")
}

///|
async test "child terminate and killed state" {
  let child = @NodeChildProcess.spawn_args(
    "node",
    ["-e", "setTimeout(() => {}, 5000)"],
  )
  assert_true(child.is_running())
  ignore(child.terminate())
  ignore(child.wait_exit())
  assert_true(child.killed())
  assert_false(child.is_running())
}
