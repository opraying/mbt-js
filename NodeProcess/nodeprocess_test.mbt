///|
test "cwd and version are non-empty" {
  assert_true(@NodeProcess.cwd().length() > 0)
  assert_true(@NodeProcess.version().has_prefix("v"))
  assert_true(@NodeProcess.pid() > 0)
}

///|
test "argv env and next_tick" {
  assert_true(@NodeProcess.argv().length() > 0)
  ignore(@NodeProcess.env())
  ignore(@NodeProcess.stdout())
  ignore(@NodeProcess.stderr())
  ignore(@NodeProcess.stdin())
  assert_true(@NodeProcess.platform().length() > 0)
  assert_true(@NodeProcess.arch().length() > 0)
  ignore(@NodeProcess.hrtime())
  ignore(@NodeProcess.memory_usage())
  assert_true(@NodeProcess.uptime() >= 0.0)
  @NodeProcess.next_tick(@JsRuntime.from_fn0(fn() { () }))
  assert_true(@NodeProcess.exec_path().length() > 0)
  ignore(@NodeProcess.ppid())
  ignore(@NodeProcess.exit_code())
  ignore(@NodeProcess.versions())
}
