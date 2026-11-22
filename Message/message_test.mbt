///|
fn new_channel() -> @Message.MessageChannel raise @JsRuntime.JsError {
  @Message.MessageChannel::MessageChannel()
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
  port1.post_message_2(@JsRuntime.any("mbt-js"))
  port1.close()
  port2.close()
}
