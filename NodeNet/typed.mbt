///|
/// - **Overlay**: raii-async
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
  let active : Ref[Bool] = { val: true, }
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
/// Subscribe to `"data"` events on this `Socket` delivering `Bytes`.
/// Docs: https://nodejs.org/api/net.html#event-data
pub fn Socket::on_data(
  self : Socket,
  handler : (Bytes) -> Unit,
) -> @JsRuntime.Subscription {
  let raw = self.as_any()
  let listener = @JsRuntime.nodenet_socket_on_data(raw, handler)
  let active : Ref[Bool] = { val: true, }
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
/// Bind this `NetServer` to `(port, host?)` and resolve with the actual bound TCP port
/// (including ephemeral `port=0` assignments).
/// Docs: https://nodejs.org/api/net.html#serverlisten
pub async fn NetServer::listen_port(
  self : NetServer,
  port : Int32,
  host? : String,
) -> Int32 raise @JsRuntime.JsError {
  let bag = @JsRuntime.Promise::with_resolvers()
  let resolve = bag.get("resolve")
  let reject = bag.get("reject")
  let raw = self.as_any()
  let on_err : Ref[@JsRuntime.Any] = { val: @JsRuntime.undefined(), }
  let on_listen : Ref[@JsRuntime.Any] = { val: @JsRuntime.undefined(), }
  on_listen.val = @JsRuntime.from_fn0(fn() {
    ignore(raw.call("removeListener", [@JsRuntime.any("error"), on_err.val]))
    let addr = raw.call("address", [])
    let actual = if @JsRuntime.is_object(addr) {
      @JsRuntime.to_int32(addr.get("port"))
    } else {
      port
    }
    ignore(resolve.invoke([@JsRuntime.any(actual)]))
  })
  on_err.val = @JsRuntime.from_fn1(fn(err : @JsRuntime.Any) {
    ignore(
      raw.call("removeListener", [@JsRuntime.any("listening"), on_listen.val]),
    )
    ignore(reject.invoke([err]))
  })
  ignore(raw.call("once", [@JsRuntime.any("error"), on_err.val]))
  errdefer {
    ignore(raw.call("removeListener", [@JsRuntime.any("error"), on_err.val]))
    ignore(
      raw.call("removeListener", [@JsRuntime.any("listening"), on_listen.val]),
    )
  }
  ignore(
    @JsRuntime.try_sync(fn() {
      match host {
        None => raw.call("listen", [@JsRuntime.any(port), on_listen.val])
        Some(h) =>
          raw.call("listen", [
            @JsRuntime.any(port),
            @JsRuntime.any(h),
            on_listen.val,
          ])
      }
    }),
  )
  let p : @JsRuntime.Promise[@JsRuntime.Any] = bag.get("promise").cast()
  @JsRuntime.to_int32(p.wait())
}

///|
/// Close this `NetServer` and await completion of its close callback.
/// Docs: https://nodejs.org/api/net.html#serverclosecallback
pub async fn NetServer::close_async(
  self : NetServer,
) -> Unit raise @JsRuntime.JsError {
  let bag = @JsRuntime.Promise::with_resolvers()
  let resolve = bag.get("resolve")
  let raw = self.as_any()
  let cb = @JsRuntime.from_fn0(fn() {
    ignore(resolve.invoke([@JsRuntime.undefined()]))
  })
  ignore(
    @JsRuntime.try_sync(fn() { raw.call("close", [cb]) }) catch {
      _ => {
        ignore(resolve.invoke([@JsRuntime.undefined()]))
        @JsRuntime.undefined()
      }
    },
  )
  let p : @JsRuntime.Promise[Unit] = bag.get("promise").cast()
  p.wait()
}
