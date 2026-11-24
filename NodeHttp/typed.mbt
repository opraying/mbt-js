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
/// Close this `http.Server` and await completion of its close callback.
/// Docs: https://nodejs.org/api/http.html#serverclosecallback
pub async fn Server::close_async(self : Server) -> Unit raise @JsRuntime.JsError {
  nodehttp_server_close_async(self).wait()
}
