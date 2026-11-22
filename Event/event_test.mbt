///|
fn ping_event() -> @Event.Event raise @JsRuntime.JsError {
  @Event.Event::Event("ping")
}

///|
test "event type is ping" {
  let event = @Event.Event::Event("ping")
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
  let target = @Event.EventTarget::EventTarget()
  let event = @Event.Event::Event("ping")
  assert_eq(target.dispatch_event(event), true)
}

///|
test "event target add_event_listener" {
  let target = @Event.EventTarget::EventTarget()
  target.add_event_listener("ping", @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }))
  target.add_event_listener(
    "ping",
    @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }),
    capture=true,
  )
  assert_eq(target.dispatch_event(@Event.Event::Event("ping")), true)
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
  let event = @Event.Event::Event("ping", bubbles=true)
  assert_eq(event.type_(), "ping")
  assert_eq(event.bubbles(), true)
}

///|
test "custom event constructor" {
  let event = @Event.CustomEvent::CustomEvent("ping")
  let _ = event.detail()
  let as_ev = event.as_event()
  assert_eq(as_ev.type_(), "ping")
}

///|
test "error event constructor" {
  let event = @Event.ErrorEvent::ErrorEvent("error")
  assert_eq(event.message(), "")
}

///|
test "message event constructor" {
  let event = @Event.MessageEvent::MessageEvent("message")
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
    let ev = @Event.PromiseRejectionEvent::PromiseRejectionEvent(
      "unhandledrejection",
      promise=p,
    )
    ignore(ev.promise())
    ignore(ev.reason())
  }
}
