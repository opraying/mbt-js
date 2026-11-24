///|
/// Write `Bytes` to this `ServerResponse`.
/// Docs: https://nodejs.org/api/http.html
pub fn ServerResponse::write_bytes(
  self : ServerResponse,
  data : Bytes,
) -> Bool raise @JsRuntime.JsError {
  self.write(@JsRuntime.bytes_to_uint8_array(data))
}

///|
/// End this `ServerResponse` with `Bytes`.
/// Docs: https://nodejs.org/api/http.html
pub fn ServerResponse::end_bytes(
  self : ServerResponse,
  data : Bytes,
) -> ServerResponse raise @JsRuntime.JsError {
  @JsRuntime.from_any(self.end(chunk=@JsRuntime.bytes_to_uint8_array(data)))
}

///|
/// Drain the entire `IncomingMessage` request/response body as `Bytes`
/// using its async iterator (`[Symbol.asyncIterator]`).
/// Docs: https://nodejs.org/api/http.html
pub async fn IncomingMessage::read_body_bytes(
  self : IncomingMessage,
) -> Bytes raise @JsRuntime.JsError {
  let chunks : Array[Bytes] = []
  let raw = self.as_any()
  while @JsRuntime.async_iter_next(raw) is Some(chunk) {
    let bs = @JsRuntime.bytes_from_uint8_array(chunk) catch {
      _ => @JsRuntime.bytes_from_array_buffer(chunk)
    }
    chunks.push(bs)
  }
  @JsRuntime.concat_bytes(chunks)
}

///|
/// Read a request/response HTTP header (case-insensitive) as `String?`.
/// Docs: https://nodejs.org/api/http.html#messageheaders
pub fn IncomingMessage::header(self : IncomingMessage, name : String) -> String? {
  let raw = self.headers().get(name.to_lower())
  if @JsRuntime.is_nullish(raw) {
    None
  } else {
    Some(raw.to_string())
  }
}

///|
/// Create an `http.Server` with a strongly-typed `(IncomingMessage, ServerResponse) -> Unit` handler.
/// Docs: https://nodejs.org/api/http.html#httpcreateserveroptions-requestlistener
pub fn create_typed_server(
  handler : (IncomingMessage, ServerResponse) -> Unit,
) -> Server raise @JsRuntime.JsError {
  create_server(listener=@JsRuntime.from_fn2(handler))
}

///|
extern "js" fn nodehttp_server_listen_port(
  srv : Server,
  port : Int,
  host : @JsRuntime.Any,
) -> @JsRuntime.Promise[Int] =
  #| (srv, port, host) => new Promise((resolve, reject) => {
  #|   const onErr = (err) => { reject(err); };
  #|   srv.once("error", onErr);
  #|   const onListen = () => {
  #|     srv.removeListener("error", onErr);
  #|     const addr = srv.address();
  #|     resolve(addr && typeof addr === "object" ? (addr.port | 0) : (port | 0));
  #|   };
  #|   if (host === undefined) srv.listen(port, onListen);
  #|   else srv.listen(port, host, onListen);
  #| })

///|
/// Bind this `http.Server` to `(port, host?)` and resolve with the actual bound TCP port
/// (including ephemeral `port=0` assignments).
/// Docs: https://nodejs.org/api/http.html#serverlisten
pub async fn Server::listen_port(
  self : Server,
  port : Int,
  host? : String,
) -> Int raise @JsRuntime.JsError {
  nodehttp_server_listen_port(self, port, @JsRuntime.from_option_undef(host)).wait()
}

///|
extern "js" fn nodehttp_server_close_async(
  srv : Server,
) -> @JsRuntime.Promise[Unit] =
  #| (srv) => new Promise((resolve) => {
  #|   try {
  #|     srv.close(() => resolve(undefined));
  #|   } catch (_) {
  #|     resolve(undefined);
  #|   }
  #| })

///|
/// Set a response HTTP header without returning raw `Any`.
/// Docs: https://nodejs.org/api/http.html#responsesetheadername-value
pub fn ServerResponse::set_header_unit(
  self : ServerResponse,
  name : String,
  value : String,
) -> Unit raise @JsRuntime.JsError {
  ignore(self.set_header(name, value))
}

///|
/// Subscribe to `"close"` on this `ServerResponse` (ideal for SSE client cleanup).
/// Docs: https://nodejs.org/api/http.html#event-close_2
pub fn ServerResponse::on_close(
  self : ServerResponse,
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

///|
/// Subscribe to `"close"` on this `IncomingMessage`.
/// Docs: https://nodejs.org/api/http.html#event-close
pub fn IncomingMessage::on_close(
  self : IncomingMessage,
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

///|
extern "js" fn nodehttp_server_on_upgrade(
  srv : Server,
  handler : (IncomingMessage, @NodeNet.Socket, Bytes) -> Unit,
) -> @JsRuntime.Any =
  #| (srv, handler) => {
  #|   const fn_ = (req, socket, head) => {
  #|     const bytes = head instanceof Uint8Array
  #|       ? new Uint8Array(head.buffer, head.byteOffset, head.byteLength)
  #|       : new Uint8Array(0);
  #|     handler(req, socket, bytes);
  #|   };
  #|   srv.on("upgrade", fn_);
  #|   return fn_;
  #| }

///|
/// Subscribe to HTTP `"upgrade"` events (e.g. RFC 6455 WebSocket handshakes)
/// with a strongly-typed `(IncomingMessage, NodeNet.Socket, head: Bytes) -> Unit` handler.
/// Docs: https://nodejs.org/api/http.html#event-upgrade
pub fn Server::on_upgrade(
  self : Server,
  handler : (IncomingMessage, @NodeNet.Socket, Bytes) -> Unit,
) -> @JsRuntime.Subscription {
  let listener = nodehttp_server_on_upgrade(self, handler)
  let raw = self.as_any()
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("upgrade"), listener]))
    },
    is_active=fn() { active.val },
  )
}

///|
/// Close this `http.Server` and await completion of its close callback.
/// Docs: https://nodejs.org/api/http.html#serverclosecallback
pub async fn Server::close_async(self : Server) -> Unit raise @JsRuntime.JsError {
  nodehttp_server_close_async(self).wait()
}
