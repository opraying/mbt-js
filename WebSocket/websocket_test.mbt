///|
test "WebSocket skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("WebSocket")) {
    ()
  } else {
    let ws = try {
      Some(@WebSocket.WebSocket::WebSocket("ws://127.0.0.1:1"))
    } catch {
      _ => None
    }
    match ws {
      None => ()
      Some(socket) => {
        ignore(socket.ready_state())
        ignore(socket.url())
        ignore(socket.buffered_amount())
        ignore(socket.protocol())
        ignore(@WebSocket.WebSocket::connecting())
        try {
          socket.send("x")
        } catch {
          _ => ()
        }
        try {
          socket.close()
        } catch {
          _ => ()
        }
      }
    }
  }
}
