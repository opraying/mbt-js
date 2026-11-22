///|
test "event emitter constructs" {
  let ee = @NodeEvents.EventEmitter::EventEmitter()
  ignore(ee.as_any())
}

///|
test "once off listener_count" {
  let ee = @NodeEvents.EventEmitter::EventEmitter()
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
  let ee = @NodeEvents.EventEmitter::EventEmitter()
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
