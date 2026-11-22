///|
test "Worker skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("Worker")) {
    ()
  } else {
    try {
      let w = @Worker.Worker::new("data:text/javascript,")
      w.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
      let sub_msg = w.on_message(fn(_ev) { () })
      let sub_err = w.on_error(fn(_ev) { () })
      sub_msg.cancel()
      sub_err.cancel()
      w.post_message_with_options(@JsRuntime.any(1), transfer=[])
      w.terminate()
    } catch {
      _ => ()
    }
  }
}
