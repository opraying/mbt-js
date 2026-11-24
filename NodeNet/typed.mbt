///|
/// Subscribe to `"connection"` events on this `NetServer` with a typed
/// `(Socket) -> Unit` handler. `cancel()` detaches via `off`.
/// Docs: https://nodejs.org/api/net.html
pub fn NetServer::on_connection(
  self : NetServer,
  handler : (Socket) -> Unit,
) -> @JsRuntime.Subscription {
  let listener = @JsRuntime.from_fn1(handler)
  let raw = self.as_any()
  ignore(raw.call("on", [@JsRuntime.any("connection"), listener]))
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("connection"), listener]))
    },
    is_active=fn() { active.val },
  )
}

///|
/// Write `Bytes` directly to this TCP `Socket`.
/// Docs: https://nodejs.org/api/net.html#socketwritedata-encoding-callback
pub fn Socket::write_bytes(
  self : Socket,
  data : Bytes,
) -> Bool raise @JsRuntime.JsError {
  self.write(@JsRuntime.bytes_to_uint8_array(data))
}

///|
extern "js" fn nodenet_socket_on_data(
  sock : Socket,
  handler : (Bytes) -> Unit,
) -> @JsRuntime.Any =
  #| (sock, handler) => {
  #|   const fn_ = (chunk) => {
  #|     const bytes = chunk instanceof Uint8Array
  #|       ? new Uint8Array(chunk.buffer, chunk.byteOffset, chunk.byteLength)
  #|       : new TextEncoder().encode(String(chunk));
  #|     handler(bytes);
  #|   };
  #|   sock.on("data", fn_);
  #|   return fn_;
  #| }

///|
/// Subscribe to `"data"` events on this `Socket` delivering `Bytes`.
/// Docs: https://nodejs.org/api/net.html#event-data
pub fn Socket::on_data(
  self : Socket,
  handler : (Bytes) -> Unit,
) -> @JsRuntime.Subscription {
  let listener = nodenet_socket_on_data(self, handler)
  let raw = self.as_any()
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("data"), listener]))
    },
    is_active=fn() { active.val },
  )
}

///|
/// Subscribe to `"close"` events on this `Socket`.
/// Docs: https://nodejs.org/api/net.html#event-close_1
pub fn Socket::on_close(
  self : Socket,
  handler : () -> Unit,
) -> @JsRuntime.Subscription {
  let listener = @JsRuntime.from_fn0(handler)
  let raw = self.as_any()
  ignore(raw.call("on", [@JsRuntime.any("close"), listener]))
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("close"), listener]))
    },
    is_active=fn() { active.val },
  )
}
