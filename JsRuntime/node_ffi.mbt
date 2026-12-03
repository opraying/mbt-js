///|
/// Node.js-specific `extern "js"` FFI bridges kept in `JsRuntime` so `Node*`
/// packages contain zero `extern "js"` declarations.

///|
extern "js" fn ffi_nodenet_socket_on_data(
  sock : Any,
  handler : (Bytes) -> Unit,
  enc : Any,
) -> Any =
  #| (sock, handler, enc) => {
  #|   const fn_ = (chunk) => {
  #|     const bytes = chunk instanceof Uint8Array
  #|       ? new Uint8Array(chunk)
  #|       : (enc ? enc : new TextEncoder()).encode(String(chunk));
  #|     handler(bytes);
  #|   };
  #|   sock.on("data", fn_);
  #|   return fn_;
  #| }

///|
/// Subscribe to `"data"` events on a Node.js `net.Socket`, forwarding each
/// chunk as `Bytes` to `handler`. Returns the JS listener for `off("data", fn)`.
pub fn nodenet_socket_on_data(sock : Any, handler : (Bytes) -> Unit) -> Any {
  ffi_nodenet_socket_on_data(sock, handler, shared_text_encoder)
}

///|
extern "js" fn ffi_nodehttp_server_listen_port_start(
  srv : Any,
  port : Int32,
  host : Any,
) -> Any =
  #| (srv, port, host) => {
  #|   let cancel = () => {};
  #|   const promise = new Promise((resolve, reject) => {
  #|     const onListen = () => {
  #|       srv.removeListener("error", onErr);
  #|       const addr = srv.address();
  #|       resolve(addr && typeof addr === "object" ? (addr.port | 0) : (port | 0));
  #|     };
  #|     const onErr = (err) => {
  #|       srv.removeListener("listening", onListen);
  #|       reject(err);
  #|     };
  #|     cancel = () => {
  #|       srv.removeListener("error", onErr);
  #|       srv.removeListener("listening", onListen);
  #|     };
  #|     srv.once("error", onErr);
  #|     try {
  #|       if (host === undefined) srv.listen(port, onListen);
  #|       else srv.listen(port, host, onListen);
  #|     } catch (err) {
  #|       cancel();
  #|       reject(err);
  #|     }
  #|   });
  #|   return { promise, cancel };
  #| }

///|
/// Bind a Node.js `http.Server` to `(port, host)` (`undefined` for default)
/// and resolve with the actual bound TCP port.
pub fn nodehttp_server_listen_port(
  srv : Any,
  port : Int32,
  host : Any,
) -> Promise[Int32] {
  ffi_nodehttp_server_listen_port_start(srv, port, host).get("promise").cast()
}

///|
/// Bind a Node.js `http.Server` to `(port, host)` (`undefined` for default),
/// removing both `"error"` and `"listening"` listeners on failure or async
/// cancellation, and resolve with the actual bound TCP port.
pub async fn nodehttp_server_listen_port_async(
  srv : Any,
  port : Int32,
  host : Any,
) -> Int32 raise JsError {
  let bag = ffi_nodehttp_server_listen_port_start(srv, port, host)
  let cancel = bag.get("cancel")
  errdefer ignore(cancel.invoke([]))
  let p : Promise[Int32] = bag.get("promise").cast()
  p.wait()
}

///|
extern "js" fn ffi_nodehttp_server_close_async(srv : Any) -> Promise[Unit] =
  #| (srv) => new Promise((resolve) => {
  #|   try {
  #|     srv.close(() => resolve(undefined));
  #|   } catch (_) {
  #|     resolve(undefined);
  #|   }
  #| })

///|
/// Close a Node.js `http.Server` and resolve when its close callback fires.
pub fn nodehttp_server_close_async(srv : Any) -> Promise[Unit] {
  ffi_nodehttp_server_close_async(srv)
}

///|
extern "js" fn ffi_nodehttp_server_on_upgrade(
  srv : Any,
  handler : (Any, Any, Bytes) -> Unit,
) -> Any =
  #| (srv, handler) => {
  #|   const fn_ = (req, socket, head) => {
  #|     const bytes = head instanceof Uint8Array
  #|       ? new Uint8Array(head)
  #|       : new Uint8Array(0);
  #|     handler(req, socket, bytes);
  #|   };
  #|   srv.on("upgrade", fn_);
  #|   return fn_;
  #| }

///|
/// Subscribe to `"upgrade"` events on a Node.js `http.Server`, passing
/// `(req, socket, head_bytes)` to `handler`. Returns the JS listener for
/// `off("upgrade", fn)`.
pub fn nodehttp_server_on_upgrade(
  srv : Any,
  handler : (Any, Any, Bytes) -> Unit,
) -> Any {
  ffi_nodehttp_server_on_upgrade(srv, handler)
}

///|
extern "js" fn ffi_nodedgram_bind_port_start(
  sock : Any,
  port : Int32,
  address : Any,
) -> Any =
  #| (sock, port, address) => {
  #|   let cancel = () => {};
  #|   const promise = new Promise((resolve, reject) => {
  #|     const onListen = () => {
  #|       sock.removeListener("error", onErr);
  #|       const addr = sock.address();
  #|       resolve(addr && typeof addr === "object" ? (addr.port | 0) : (port | 0));
  #|     };
  #|     const onErr = (err) => {
  #|       sock.removeListener("listening", onListen);
  #|       reject(err);
  #|     };
  #|     cancel = () => {
  #|       sock.removeListener("error", onErr);
  #|       sock.removeListener("listening", onListen);
  #|     };
  #|     sock.once("error", onErr);
  #|     try {
  #|       if (address === undefined) sock.bind(port, onListen);
  #|       else sock.bind(port, address, onListen);
  #|     } catch (err) {
  #|       cancel();
  #|       reject(err);
  #|     }
  #|   });
  #|   return { promise, cancel };
  #| }

///|
/// Bind a Node.js `dgram.Socket` to `(port, address)` (`undefined` for default)
/// and resolve with the actual bound UDP port.
pub fn nodedgram_bind_port(
  sock : Any,
  port : Int32,
  address : Any,
) -> Promise[Int32] {
  ffi_nodedgram_bind_port_start(sock, port, address).get("promise").cast()
}

///|
/// Bind a Node.js `dgram.Socket` to `(port, address)` (`undefined` for default),
/// removing both `"error"` and `"listening"` listeners on failure or async
/// cancellation, and resolve with the actual bound UDP port.
pub async fn nodedgram_bind_port_async(
  sock : Any,
  port : Int32,
  address : Any,
) -> Int32 raise JsError {
  let bag = ffi_nodedgram_bind_port_start(sock, port, address)
  let cancel = bag.get("cancel")
  errdefer ignore(cancel.invoke([]))
  let p : Promise[Int32] = bag.get("promise").cast()
  p.wait()
}

///|
extern "js" fn ffi_nodedgram_on_message(
  sock : Any,
  handler : (Bytes, String, String, Any, Any) -> Unit,
) -> Any =
  #| (sock, handler) => {
  #|   const fn_ = (msg, rinfo) => {
  #|     const bytes = msg instanceof Uint8Array
  #|       ? new Uint8Array(msg)
  #|       : new Uint8Array(0);
  #|     handler(
  #|       bytes,
  #|       String(rinfo?.address ?? ""),
  #|       String(rinfo?.family ?? ""),
  #|       (rinfo?.port ?? 0) | 0,
  #|       (rinfo?.size ?? bytes.length) | 0,
  #|     );
  #|   };
  #|   sock.on("message", fn_);
  #|   return fn_;
  #| }

///|
/// Subscribe to `"message"` events on a Node.js `dgram.Socket`, passing
/// `(bytes, address, family, port_raw, size_raw)` to `handler`. Returns the JS
/// listener for `off("message", fn)`.
pub fn nodedgram_on_message(
  sock : Any,
  handler : (Bytes, String, String, Any, Any) -> Unit,
) -> Any {
  ffi_nodedgram_on_message(sock, handler)
}

///|
extern "js" fn ffi_nodedgram_close_async(sock : Any) -> Promise[Unit] =
  #| (sock) => new Promise((resolve) => {
  #|   try {
  #|     sock.close(() => resolve(undefined));
  #|   } catch (_) {
  #|     resolve(undefined);
  #|   }
  #| })

///|
/// Close a Node.js `dgram.Socket` and resolve when its close callback fires.
pub fn nodedgram_close_async(sock : Any) -> Promise[Unit] {
  ffi_nodedgram_close_async(sock)
}
