///|
test "event emitter constructs" {
  let ee = @NodeEvents.EventEmitter::new()
  ignore(ee.as_any())
}

///|
test "once off listener_count" {
  let ee = @NodeEvents.EventEmitter::new()
  let cb = @JsRuntime.from_fn0(fn() { () })
  ignore(ee.once("x", cb))
  assert_eq(ee.listener_count("x"), 1)
  ignore(ee.off("x", cb))
  assert_eq(ee.listener_count("x"), 0)
  ignore(ee.remove_all_listeners())
  ignore(ee.event_names())
}

///|
async test "events.once wait" {
  let ee = @NodeEvents.EventEmitter::new()
  ignore(
    @JsRuntime.set_timeout(
      fn() {
        try {
          ignore(ee.emit("x"))
        } catch {
          _ => ()
        }
      },
      0,
    ),
  )
  ignore(@NodeEvents.once(ee.as_any(), "x"))
}
///|
test "EventEmitter::on_event receives the emitted arguments" {
  let ee = @NodeEvents.EventEmitter::new()
  let seen : Array[Int] = []
  let sub = ee.on_event("data", fn(args) {
    for a in args {
      seen.push(a.cast())
    }
  })
  ignore(ee.as_any().call("emit", [@JsRuntime.any("data"), @JsRuntime.any(1), @JsRuntime.any(2)]))
  sub.cancel()
  ignore(ee.as_any().call("emit", [@JsRuntime.any("data"), @JsRuntime.any(3)]))
  assert_eq(seen, [1, 2])
  assert_false(sub.is_active())
  assert_eq(ee.listener_count("data"), 0)
}
