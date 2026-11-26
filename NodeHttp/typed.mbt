///|
/// - **Overlay**: raii-async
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
    chunks.push(@JsRuntime.bytes_from_chunk(chunk))
  }
  @JsRuntime.concat_bytes(chunks)
}

///|
/// Read a request/response HTTP header (case-insensitive) as `String?`.
/// Docs: https://nodejs.org/api/http.html#messageheaders
pub fn IncomingMessage::header(
  self : IncomingMessage,
  name : String,
) -> String? {
  let raw = self.headers().get(name.to_lower())
  if @JsRuntime.is_nullish(raw) {
    None
  } else {
    Some(raw.to_string())
  }
}

///|
/// Read `IncomingMessage.statusCode` as `Int?` (`None` on server requests where Node sets `null`).
/// Docs: https://nodejs.org/api/http.html#messagestatuscode
pub fn IncomingMessage::status_code_opt(self : IncomingMessage) -> Int32? {
  let raw = self.as_any().get("statusCode")
  if @JsRuntime.is_nullish(raw) {
    None
  } else {
    Some(@JsRuntime.to_int32(raw))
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
/// Bind this `http.Server` to `(port, host?)` and resolve with the actual bound TCP port
/// (including ephemeral `port=0` assignments).
/// Docs: https://nodejs.org/api/http.html#serverlisten
pub async fn Server::listen_port(
  self : Server,
  port : Int32,
  host? : String,
) -> Int32 raise @JsRuntime.JsError {
  @JsRuntime.nodehttp_server_listen_port(
    self.as_any(),
    port,
    @JsRuntime.from_option_undef(host),
  ).wait()
}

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
  let active : Ref[Bool] = { val: true, }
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
  let active : Ref[Bool] = { val: true, }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("close"), listener]))
    },
    is_active=fn() { active.val },
  )
}

///|
/// Subscribe to HTTP `"upgrade"` events (e.g. RFC 6455 WebSocket handshakes)
/// with a strongly-typed `(IncomingMessage, NodeNet.Socket, head: Bytes) -> Unit` handler.
/// Docs: https://nodejs.org/api/http.html#event-upgrade
pub fn Server::on_upgrade(
  self : Server,
  handler : (IncomingMessage, @NodeNet.Socket, Bytes) -> Unit,
) -> @JsRuntime.Subscription {
  let raw = self.as_any()
  let listener = @JsRuntime.nodehttp_server_on_upgrade(raw, fn(
    req_raw,
    sock_raw,
    head,
  ) {
    handler(@JsRuntime.from_any(req_raw), @JsRuntime.from_any(sock_raw), head)
  })
  let active : Ref[Bool] = { val: true, }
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
pub async fn Server::close_async(
  self : Server,
) -> Unit raise @JsRuntime.JsError {
  @JsRuntime.nodehttp_server_close_async(self.as_any()).wait()
}
