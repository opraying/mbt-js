///|
test "Worker skipped when missing" {
  ignore(@Worker.Worker::post_text)
  ignore(@Worker.Worker::post_bytes)
  ignore(@Worker.Worker::on_message_error)
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("Worker")) {
    ()
  } else {
    try {
      let w = @Worker.Worker::new("data:text/javascript,")
      w.set_onmessage(fn(_ev) { () })
      let sub_msg = w.on_message(fn(_ev) { () })
      let sub_err = w.on_error(fn(_ev) { () })
      let sub_merr = w.on_message_error(fn(_ev) { () })
      sub_msg.cancel()
      sub_err.cancel()
      sub_merr.cancel()
      w.post_text("ping")
      w.post_bytes(b"ping")
      w.post_message_with_options(@JsRuntime.any(1), transfer=[])
      w.terminate()
    } catch {
      _ => ()
    }
  }
}
