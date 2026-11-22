///|
test "SharedWorker skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("SharedWorker")) {
    ()
  } else {
    try {
      let w = @SharedWorker.SharedWorker::SharedWorker("data:text/javascript,")
      ignore(w.port())
    } catch {
      _ => ()
    }
    let _w : @SharedWorker.SharedWorker? = None
  }
}
