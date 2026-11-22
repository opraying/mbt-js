///|
test "BroadcastChannel skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("BroadcastChannel")) {
    ()
  } else {
    let ch = @BroadcastChannel.BroadcastChannel::new("mbt-js")
    assert_eq(ch.name(), "mbt-js")
    ch.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
    let s1 = ch.on_message(fn(_ev) { () })
    let s2 = ch.on_error(fn(_ev) { () })
    s1.cancel()
    s2.cancel()
    ch.post_message(@JsRuntime.any(1))
    ch.close()
  }
}
