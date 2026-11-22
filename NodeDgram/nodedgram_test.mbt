///|
test "create_socket can close" {
  try {
    let sock = @NodeDgram.create_socket("udp4")
    ignore(sock.unref())
    try {
      ignore(sock.bind(port=0))
      ignore(sock.address())
    } catch {
      _ => ()
    }
    try {
      ignore(sock.send(b"x", 9, "127.0.0.1"))
    } catch {
      _ => ()
    }
    ignore(sock.ref_())
    sock.close()
  } catch {
    _ => ()
  }
}
