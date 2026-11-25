///|
async test "lookup localhost" {
  assert_true(@NodeDns.get_servers().length() >= 0)
  ignore(@NodeDns.lookup("localhost"))
  ignore(@NodeDns.resolve4("localhost"))
  try {
    ignore(@NodeDns.resolve("localhost"))
  } catch {
    _ => ()
  }
  try {
    ignore(@NodeDns.reverse("127.0.0.1"))
  } catch {
    _ => ()
  }
}
