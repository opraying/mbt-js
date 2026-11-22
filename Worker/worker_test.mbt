///|
test "Worker skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("Worker")) {
    ()
  } else {
    try {
      let w = @Worker.Worker::new("data:text/javascript,")
      w.set_onmessage(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
      w.post_message_with_options(@JsRuntime.any(1))
      w.terminate()
    } catch {
      _ => ()
    }
  }
}
