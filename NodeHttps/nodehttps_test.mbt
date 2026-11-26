///|
test "https global agent is present" {
  ignore(@NodeHttps.global_agent())
  ignore(@NodeHttps.get)
  ignore(@NodeHttps.request)
  ignore(@NodeHttps.create_server()) catch {
    _ => ()
  }
}
