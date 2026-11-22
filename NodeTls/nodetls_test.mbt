///|
test "root_certificates is non-empty" {
  assert_true(@NodeTls.root_certificates().length() > 0)
}

///|
test "connect is a function" {
  ignore(@NodeTls.connect)
  assert_true(@NodeTls.get_ciphers().length() > 0)
  try {
    ignore(@NodeTls.create_server())
  } catch {
    _ => ()
  }
}
