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
  assert_true(@NodeProcess.hrtime().length() >= 2)
  assert_true(@NodeProcess.memory_usage().rss() > 0.0)
  assert_true(@NodeProcess.uptime() >= 0.0)
  @NodeProcess.next_tick(fn() { () })
  assert_true(@NodeProcess.exec_path().length() > 0)
  ignore(@NodeProcess.ppid())
  ignore(@NodeProcess.exit_code())
  assert_true(@NodeProcess.versions().node() is Some(_))
}

///|
test "get_env, set_env, chdir, hrtime_bigint, kill" {
  let key = "MBT_JS_WEB03_TEST_ENV"
  @NodeProcess.set_env(key, "ok")
  assert_eq(@NodeProcess.get_env(key), Some("ok"))
  assert_eq(@NodeProcess.get_env("MBT_JS_MISSING_ENV_XYZ_123"), None)
  let before = @NodeProcess.cwd()
  @NodeProcess.chdir(before)
  assert_eq(@NodeProcess.cwd(), before)
  assert_true(@NodeProcess.hrtime_bigint() > 0N)
  ignore(@NodeProcess.kill(-999999, signal="SIGTERM")) catch {
    _ => ()
  }
}

///|
test "NodeProcess typed helpers" {
  let key = "MBT_JS_TYPED_TEST_ENV"
  @NodeProcess.set_env(key, "hello")
  assert_true(@NodeProcess.has_env(key))
  assert_eq(@NodeProcess.env_or(key, "fallback"), "hello")
  assert_false(@NodeProcess.has_env("MBT_JS_MISSING_ENV_XYZ_987"))
  assert_eq(
    @NodeProcess.env_or("MBT_JS_MISSING_ENV_XYZ_987", "fallback"),
    "fallback",
  )
  assert_true(@NodeProcess.env_keys().contains(key))
  assert_true(@NodeProcess.args_view().length() > 0)
  ignore(@NodeProcess.user_args())
  assert_true(@NodeProcess.pid_or(-1) > 0)
  assert_true(@NodeProcess.cwd_safe() is Some(_))
  assert_true(@NodeProcess.node_version() is Some(_))
  ignore(@NodeProcess.is_windows())
  @NodeProcess.next_tick_fn(fn() { () })
  let prev = @NodeProcess.exit_code_int()
  @NodeProcess.set_exit_code(7)
  assert_eq(@NodeProcess.exit_code_int(), Some(7))
  match prev {
    Some(c) => @NodeProcess.set_exit_code(c)
    None =>
      if @JsRuntime.is_bun() {
        @NodeProcess.set_exit_code(0)
      } else {
        @JsRuntime.global_this()["process"].set_prop_safe(
          "exitCode",
          @JsRuntime.undefined(),
        )
      }
  }
}
