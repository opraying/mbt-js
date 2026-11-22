///|
test "EventSource skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("EventSource")) {
    ()
  } else {
    let src = @EventSource.EventSource::EventSource("https://example.com/events")
    ignore(src.url())
    ignore(src.ready_state())
    ignore(@EventSource.EventSource::connecting())
    src.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
    src.close()
  }
}
