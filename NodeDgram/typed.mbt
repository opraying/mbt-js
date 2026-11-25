///|
/// - **Overlay**: raii-async
/// Remote sender metadata delivered by UDP `DgramSocket::on_message`.
/// Docs: https://nodejs.org/api/dgram.html#event-message
#derive(Eq)
pub(all) struct RemoteInfo {
  address : String
  family : String
  port : Int
  size : Int
}

///|
pub extend RemoteInfo with Eq::{equal, not_equal}

///|
pub impl Show for RemoteInfo with fn output(self, logger) {
  logger.write_string(
    "RemoteInfo(\{self.address}:\{self.port}, family=\{self.family}, size=\{self.size})",
  )
}

///|
pub extend RemoteInfo with Show::{to_string, output}

///|
/// Bind this UDP socket to `(port?, address?)` and resolve with the actual bound UDP port.
/// Docs: https://nodejs.org/api/dgram.html#socketbindport-address-callback
pub async fn DgramSocket::bind_port(
  self : DgramSocket,
  port? : Int = 0,
  address? : String,
) -> Int raise @JsRuntime.JsError {
  @JsRuntime.nodedgram_bind_port(
    self.as_any(),
    port,
    @JsRuntime.from_option_undef(address),
  ).wait()
}

///|
/// Subscribe to incoming UDP datagrams with a typed `(Bytes, RemoteInfo) -> Unit` handler.
/// Docs: https://nodejs.org/api/dgram.html#event-message
pub fn DgramSocket::on_message(
  self : DgramSocket,
  handler : (Bytes, RemoteInfo) -> Unit,
) -> @JsRuntime.Subscription {
  let raw = self.as_any()
  let listener = @JsRuntime.nodedgram_on_message(raw, fn(
    bytes,
    address,
    family,
    port_raw,
    size_raw,
  ) {
    handler(
      bytes,
      {
        address,
        family,
        port: @JsRuntime.to_int32(port_raw),
        size: @JsRuntime.to_int32(size_raw),
      },
    )
  })
  let active : Ref[Bool] = { val: true }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any("message"), listener]))
    },
    is_active=fn() { active.val },
  )
}

///|
/// Enable or disable the `SO_BROADCAST` socket option.
/// Docs: https://nodejs.org/api/dgram.html#socketsetbroadcastflag
pub fn DgramSocket::set_broadcast(
  self : DgramSocket,
  flag : Bool,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    @JsRuntime.try_sync(fn() {
      self.as_any().call("setBroadcast", [@JsRuntime.any(flag)])
    }),
  )
}

///|
/// Join a UDP multicast group via `IP_ADD_MEMBERSHIP`.
/// Docs: https://nodejs.org/api/dgram.html#socketaddmembershipmulticastaddress-multicastinterface
pub fn DgramSocket::add_membership(
  self : DgramSocket,
  multicast_address : String,
  multicast_interface? : String,
) -> Unit raise @JsRuntime.JsError {
  let args : Array[@JsRuntime.Any] = [@JsRuntime.any(multicast_address)]
  match multicast_interface {
    Some(iface) => args.push(@JsRuntime.any(iface))
    None => ()
  }
  ignore(
    @JsRuntime.try_sync(fn() {
      self.as_any().call("addMembership", FixedArray::from_array(args))
    }),
  )
}

///|
/// Allow the Node/Bun event loop to exit if this UDP socket is the only active handle.
pub fn DgramSocket::unref_unit(self : DgramSocket) -> Unit raise @JsRuntime.JsError {
  ignore(self.unref())
}

///|
/// Keep the Node/Bun event loop alive while this UDP socket is open.
pub fn DgramSocket::ref_unit(self : DgramSocket) -> Unit raise @JsRuntime.JsError {
  ignore(self.ref_())
}

///|
/// Close this UDP socket and await completion of its close callback.
/// Docs: https://nodejs.org/api/dgram.html#socketclosecallback
pub async fn DgramSocket::close_async(
  self : DgramSocket,
) -> Unit raise @JsRuntime.JsError {
  @JsRuntime.nodedgram_close_async(self.as_any()).wait()
}
