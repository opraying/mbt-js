///|
fn ping_event() -> @Event.Event raise @JsRuntime.JsError {
  @Event.Event::new("ping")
}

///|
test "event type is ping" {
  let event = @Event.Event::new("ping")
  assert_eq(event.type_(), "ping")
  assert_eq(event.bubbles(), false)
  assert_eq(event.cancelable(), false)
  assert_eq(event.default_prevented(), false)
  event.prevent_default()
  event.stop_propagation()
  assert_eq(event.default_prevented(), false)
}

///|
test "event target dispatches event" {
  let target = @Event.EventTarget::new()
  let event = @Event.Event::new("ping")
  assert_eq(target.dispatch_event(event), true)
}

///|
test "event target add_event_listener" {
  let target = @Event.EventTarget::new()
  target.add_event_listener("ping", @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }))
  target.add_event_listener(
    "ping",
    @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }),
    capture=true,
  )
  assert_eq(target.dispatch_event(@Event.Event::new("ping")), true)
}

///|
test "event phase constants" {
  assert_eq(@Event.Event::none(), 0)
  assert_eq(@Event.Event::capturing_phase(), 1)
  assert_eq(@Event.Event::at_target(), 2)
  assert_eq(@Event.Event::bubbling_phase(), 3)
}

///|
test "helper returns event type" {
  let event = ping_event()
  assert_eq(event.type_(), "ping")
}

///|
test "event init labelled optionals set bubbles" {
  let event = @Event.Event::new("ping", bubbles=true)
  assert_eq(event.type_(), "ping")
  assert_eq(event.bubbles(), true)
}

///|
test "custom event constructor" {
  let event = @Event.CustomEvent::new("ping")
  let _ = event.detail()
  let as_ev = event.as_event()
  assert_eq(as_ev.type_(), "ping")
}

///|
test "error event constructor" {
  let event = @Event.ErrorEvent::new("error")
  assert_eq(event.message(), "")
}

///|
test "message event constructor" {
  let event = @Event.MessageEvent::new("message")
  assert_eq(event.origin(), "")
  ignore(event.source())
}

///|
test "promise rejection event constructor" {
  if @JsRuntime.is_undefined(
    @JsRuntime.global_this().get("PromiseRejectionEvent"),
  ) {
    ()
  } else {
    let p = @JsRuntime.Promise::resolve(1).to_any()
    let ev = @Event.PromiseRejectionEvent::new(
      "unhandledrejection",
      promise=p,
    )
    ignore(ev.promise())
    ignore(ev.reason())
  }
}
///|
test "EventTarget::on: dispatch twice, cancel, dispatch -> count 2" {
  let target = @Event.EventTarget::new()
  let count : Ref[Int] = { val: 0 }
  let types : Array[String] = []
  let sub = target.on("click", fn(e) {
    types.push(e.type_())
    count.val += 1
  })
  assert_true(sub.is_active())
  ignore(target.dispatch_event(@Event.Event::new("click")))
  ignore(target.dispatch_event(@Event.Event::new("click")))
  sub.cancel()
  sub.cancel()
  ignore(target.dispatch_event(@Event.Event::new("click")))
  assert_eq(count.val, 2)
  assert_eq(types, ["click", "click"])
  assert_false(sub.is_active())
}

///|
test "EventTarget::on once" {
  let target = @Event.EventTarget::new()
  let count : Ref[Int] = { val: 0 }
  let sub = target.on("ping", fn(_e) { count.val += 1 }, once=true)
  ignore(target.dispatch_event(@Event.Event::new("ping")))
  ignore(target.dispatch_event(@Event.Event::new("ping")))
  assert_eq(count.val, 1)
  assert_false(sub.is_active())
}
