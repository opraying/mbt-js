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
  target.add_event_listener(
    "ping",
    @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }),
  )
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
  let event2 = @Event.ErrorEvent::new(
    "error",
    bubbles=true,
    message="boom",
    lineno=42,
  )
  assert_eq(event2.as_event().bubbles(), true)
  assert_eq(event2.message(), "boom")
  assert_eq(event2.lineno(), 42)
}

///|
test "message event constructor" {
  let event = @Event.MessageEvent::new("message")
  assert_eq(event.origin(), "")
  assert_true(event.source() is None)
  let event2 = @Event.MessageEvent::new(
    "message",
    data=@JsRuntime.any("hi"),
    origin="https://example.com",
  )
  assert_eq(event2.origin(), "https://example.com")
  let d : String = event2.data().cast()
  assert_eq(d, "hi")
}

///|
test "Event target/current_target/source_element hit and miss" {
  let ev = @Event.Event::new("ping")
  assert_true(ev.target() is None)
  assert_true(ev.current_target() is None)
  assert_true(ev.source_element() is None)
  let t = @Event.EventTarget::new()
  let seen : Ref[Bool] = { val: false, }
  let saw_target : Ref[Bool] = { val: false, }
  let saw_cur : Ref[Bool] = { val: false, }
  let sub = t.on("ping", fn(e) {
    saw_target.val = e.target() is Some(_)
    saw_cur.val = e.current_target() is Some(_)
    seen.val = true
  })
  ignore(t.dispatch_event(ev))
  assert_true(seen.val)
  assert_true(saw_target.val)
  assert_true(saw_cur.val)
  assert_true(ev.target() is Some(_))
  assert_true(ev.current_target() is None)
  sub.cancel()
}

///|
test "promise rejection event constructor" {
  if @JsRuntime.is_undefined(
      @JsRuntime.global_this().get("PromiseRejectionEvent"),
    ) {
    ()
  } else {
    let p = @JsRuntime.Promise::resolve(1).to_any()
    let ev = @Event.PromiseRejectionEvent::new("unhandledrejection", promise=p)
    ignore(ev.promise())
    ignore(ev.reason())
  }
}

///|
test "EventTarget::on: dispatch twice, cancel, dispatch -> count 2" {
  let target = @Event.EventTarget::new()
  let count : Ref[Int32] = { val: 0, }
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
  let count : Ref[Int32] = { val: 0, }
  let sub = target.on("ping", fn(_e) { count.val += 1 }, once=true)
  ignore(target.dispatch_event(@Event.Event::new("ping")))
  ignore(target.dispatch_event(@Event.Event::new("ping")))
  assert_eq(count.val, 1)
  assert_false(sub.is_active())
}
