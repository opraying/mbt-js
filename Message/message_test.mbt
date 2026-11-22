///|
fn new_channel() -> @Message.MessageChannel raise @JsRuntime.JsError {
  @Message.MessageChannel::new()
}

///|
fn channel_port1(channel : @Message.MessageChannel) -> @Message.MessagePort {
  channel.port1()
}

///|
fn channel_port2(channel : @Message.MessageChannel) -> @Message.MessagePort {
  channel.port2()
}

///|
test "handle identity returns MessageChannel" {
  let channel = new_channel()
  let port1 = channel.port1()
  let port2 = channel.port2()
  port1.start()
  port2.start()
  port1.close()
  port2.close()
}

///|
test "MessagePort start post_message_2 and close" {
  let channel = new_channel()
  let port1 = channel_port1(channel)
  let port2 = channel_port2(channel)
  port1.start()
  port2.start()
  port1.post_message_with_options(@JsRuntime.any("mbt-js"))
  port1.close()
  port2.close()
}

///|
async test "MessagePort on_message and transfer" {
  let channel = new_channel()
  let port1 = channel.port1()
  let port2 = channel.port2()
  let bag = @JsRuntime.Promise::with_resolvers()
  let sub_msg = port1.on_message(fn(ev) {
    ignore(bag["resolve"].invoke([ev["data"]]))
  })
  let sub_err = port1.on_error(fn(_ev) { () })
  port2.post_message_with_options(@JsRuntime.any("ping"), transfer=[])
  let p : @JsRuntime.Promise[String] = bag["promise"].cast()
  assert_eq(p.wait(), "ping")
  sub_msg.cancel()
  sub_err.cancel()
  port1.close()
  port2.close()
}
