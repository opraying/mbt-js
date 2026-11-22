///|
test "EventSource skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("EventSource")) {
    ()
  } else {
    let src = @EventSource.EventSource::new("https://example.com/events")
    ignore(src.url())
    ignore(src.ready_state())
    ignore(@EventSource.EventSource::connecting())
    src.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
    let s1 = src.on_open(fn(_e) { () })
    let s2 = src.on_message(fn(_e) { () })
    let s3 = src.on_error(fn(_e) { () })
    s1.cancel()
    s2.cancel()
    s3.cancel()
    src.close()
  }
}
