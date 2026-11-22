///|
test "WebSocket skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("WebSocket")) {
    ()
  } else {
    let ws = try {
      Some(@WebSocket.WebSocket::new("ws://127.0.0.1:1", protocols=["chat"]))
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
        ignore(socket.extensions())
        ignore(socket.binary_type())
        socket.set_binary_type("arraybuffer")
        ignore(socket.as_event_target())
        let s1 = socket.on_open(fn(_e) { () })
        let s2 = socket.on_message(fn(_m) { () })
        let s3 = socket.on_error(fn(_e) { () })
        let s4 = socket.on_close(fn(_code, _reason, _clean) { () })
        s1.cancel()
        s2.cancel()
        s3.cancel()
        s4.cancel()
        ignore(@WebSocket.WebSocket::connecting())
        try {
          socket.send("x")
          socket.send_bytes(b"xy")
          let blob = @Blob.Blob::new()
          socket.send_blob(blob)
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
