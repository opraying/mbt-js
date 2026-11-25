///|
/// - **Overlay**: sum-view
/// Payload delivered by `WebSocket::on_message`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/message_event
pub(all) enum WebSocketMessage {
  Text(String)
  Binary(Bytes)
  Other(@JsRuntime.Any)
}

///|
/// Send binary `Bytes` over this `WebSocket`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/send
pub fn WebSocket::send_bytes(
  self : WebSocket,
  data : Bytes,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    @JsRuntime.try_sync(fn() {
      self.as_any().call("send", [@JsRuntime.bytes_to_uint8_array(data)])
    }),
  )
}

///|
/// Send a `@Blob.Blob` over this `WebSocket`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/send
pub fn WebSocket::send_blob(
  self : WebSocket,
  data : @Blob.Blob,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    @JsRuntime.try_sync(fn() { self.as_any().call("send", [data.as_any()]) }),
  )
}

///|
/// Subscribe to `open` events on this `WebSocket`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/open_event
pub fn WebSocket::on_open(
  self : WebSocket,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("open", handler)
}

///|
/// Subscribe to `message` events on this `WebSocket`, decoding text or binary
/// payloads (`ArrayBuffer` / `ArrayBufferView`) into `WebSocketMessage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/message_event
pub fn WebSocket::on_message(
  self : WebSocket,
  handler : (WebSocketMessage) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("message", fn(ev) {
    let data = ev.as_any()["data"]
    if @JsRuntime.js_typeof(data) == "string" {
      handler(Text(data.cast()))
    } else {
      let msg = try {
        Binary(@JsRuntime.bytes_from_uint8_array(data))
      } catch {
        _ =>
          try {
            Binary(@JsRuntime.bytes_from_array_buffer(data))
          } catch {
            _ => Other(data)
          }
      }
      handler(msg)
    }
  })
}

///|
/// Subscribe to `error` events on this `WebSocket`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/error_event
pub fn WebSocket::on_error(
  self : WebSocket,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("error", handler)
}

///|
/// Subscribe to `close` events on this `WebSocket`, receiving
/// `(code, reason, was_clean)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WebSocket/close_event
pub fn WebSocket::on_close(
  self : WebSocket,
  handler : (Int, String, Bool) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("close", fn(ev) {
    let raw = ev.as_any()
    let code : Int = match @JsRuntime.identity_option(raw["code"]) {
      Some(c) => c
      None => 0
    }
    let reason : String = match @JsRuntime.identity_option(raw["reason"]) {
      Some(r) => r
      None => ""
    }
    let was_clean : Bool = match @JsRuntime.identity_option(raw["wasClean"]) {
      Some(w) => w
      None => false
    }
    handler(code, reason, was_clean)
  })
}
