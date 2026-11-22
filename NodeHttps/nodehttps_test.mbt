///|
test "https global agent is present" {
  ignore(@NodeHttps.global_agent())
  ignore(@NodeHttps.get)
  ignore(@NodeHttps.request)
  try {
    ignore(@NodeHttps.create_server())
  } catch {
    _ => ()
  }
}
