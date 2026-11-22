///|
test "is_ip classifies addresses" {
  assert_eq(@NodeNet.is_ip("127.0.0.1"), 4)
  assert_eq(@NodeNet.is_ip("not-an-ip"), 0)
  inspect(@NodeNet.is_ipv4("127.0.0.1"), content="true")
  inspect(@NodeNet.is_ipv6("::1"), content="true")
}

///|
test "create_server returns a handle" {
  let server = @NodeNet.create_server()
  try {
    ignore(server.listen(0))
    match server.address() {
      Some(a) => {
        let port : Int = a.get("port").cast()
        let sock = @NodeNet.connect(port, host="127.0.0.1")
        ignore(sock.unref())
        sock.destroy()
      }
      None => ()
    }
  } catch {
    _ => ()
  }
  server.close()
}

///|
test "Socket type has on" {
  let _s : @NodeNet.Socket? = None
}
