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

///|
test "EventEmitter emit_args, set_max_listeners, event_names" {
  let ee = @NodeEvents.EventEmitter::new()
  ignore(ee.set_max_listeners(20))
  let got : Array[Int] = []
  let sub = ee.on_event("sum", fn(args) {
    let a : Int = args[0].cast()
    let b : Int = args[1].cast()
    got.push(a + b)
  })
  assert_eq(ee.event_names().length(), 1)
  assert_true(ee.emit_args("sum", [@JsRuntime.any(10), @JsRuntime.any(32)]))
  assert_eq(got, [42])
  sub.cancel()
}
