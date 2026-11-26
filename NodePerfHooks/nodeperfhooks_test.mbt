///|
test "NodePerfHooks eventLoopUtilization and monitorEventLoopDelay" {
  assert_true(@NodePerfHooks.is_available())
  assert_true(@NodePerfHooks.performance().now() >= 0.0)
  let has_elu = match @JsRuntime.builtin_module("node:perf_hooks") {
    Some(m) => @JsRuntime.js_typeof(m.get("eventLoopUtilization")) == "function"
    None => false
  }
  if has_elu {
    let elu = @NodePerfHooks.event_loop_utilization()
    assert_true(elu.idle() >= 0.0)
    assert_true(elu.active() >= 0.0)
    assert_true(elu.utilization() >= 0.0)
    let elu2 = @NodePerfHooks.event_loop_utilization(utilization1=elu)
    assert_true(elu2.idle() >= 0.0)
  }
  if !@JsRuntime.is_bun() {
    let h = @NodePerfHooks.monitor_event_loop_delay(resolution=10)
    assert_true(h.enable())
    assert_true(h.disable())
    h.reset()
    let ch = @NodePerfHooks.create_histogram(
      lowest=1.0,
      highest=1000.0,
      figures=2,
    )
    assert_true(ch.count() >= 0.0)
    assert_true(ch.min() >= 0.0)
    assert_true(ch.max() >= 0.0)
    ignore(ch.mean())
    ignore(ch.stddev())
    ignore(ch.percentile(50.0))
  }
}
