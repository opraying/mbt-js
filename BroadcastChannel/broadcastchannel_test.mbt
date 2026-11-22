///|
test "BroadcastChannel skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("BroadcastChannel")) {
    ()
  } else {
    let ch = @BroadcastChannel.BroadcastChannel::BroadcastChannel("mbt-js")
    assert_eq(ch.name(), "mbt-js")
    ch.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
    ch.post_message(@JsRuntime.any(1))
    ch.close()
  }
}
