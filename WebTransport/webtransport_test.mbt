///|
test "WebTransport skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("WebTransport")) {
    ()
  } else {
    try {
      let t = @WebTransport.WebTransport::WebTransport("https://localhost/")
      ignore(t.datagrams())
      ignore(@WebTransport.WebTransport::ready)
      ignore(@WebTransport.WebTransport::closed)
      t.close()
    } catch {
      _ => ()
    }
    let _t : @WebTransport.WebTransport? = None
  }
}
