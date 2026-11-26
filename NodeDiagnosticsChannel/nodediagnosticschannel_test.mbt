///|
test "NodeDiagnosticsChannel subscribe_typed, publish, and cancel" {
  assert_true(@NodeDiagnosticsChannel.is_available())
  let ch = @NodeDiagnosticsChannel.channel("mbt-js:test")
  assert_eq(ch.name(), "mbt-js:test")
  let seen : Array[String] = []
  let sub = ch.subscribe_typed(fn(msg, name) {
    seen.push("\{name}:\{msg.to_string()}")
  })
  assert_true(ch.has_subscribers())
  ch.publish(@JsRuntime.any("hello"))
  sub.cancel()
  ch.publish(@JsRuntime.any("ignored"))
  assert_eq(seen, ["mbt-js:test:hello"])

  // Free subscribe_typed + unsubscribe
  let free_seen : Array[String] = []
  let free_sub = @NodeDiagnosticsChannel.subscribe_typed("mbt-js:free", fn(
    msg,
    _name,
  ) {
    free_seen.push(msg.to_string())
  })
  assert_true(@NodeDiagnosticsChannel.has_subscribers("mbt-js:free"))
  @NodeDiagnosticsChannel.channel("mbt-js:free").publish(@JsRuntime.any("ping"))
  free_sub.cancel()
  assert_eq(free_seen, ["ping"])
}

///|
async test "TracingChannel trace_sync and trace_promise catch synchronous throws" {
  let tc = @NodeDiagnosticsChannel.tracing_channel("mbt-js:trace")
  let ok_val : Int32 = tc.trace_sync(@JsRuntime.from_fn0(fn() { 21 })).cast()
  assert_eq(ok_val, 21)
  if !@JsRuntime.is_bun() {
    let p_ok : Int32 = tc
      .trace_promise(
        @JsRuntime.from_fn0(fn() { @JsRuntime.Promise::resolve(99) }),
      )
      .cast()
    assert_eq(p_ok, 99)
    let sync_err = try {
      ignore(
        tc.trace_promise(
          @JsRuntime.from_fn0(fn() {
            @JsRuntime.throw_error("sync-boom")
            @JsRuntime.undefined()
          }),
        ),
      )
      false
    } catch {
      _ => true
    }
    assert_true(sync_err)
  }
}
