///|
test "exists_sync sees moon.mod" {
  assert_eq(@NodeFs.exists_sync("moon.mod"), true)
  assert_eq(@NodeFs.exists_sync("no-such-mbt-js-file"), false)
}

///|
test "mkdir readdir stat copy rename unlink rm" {
  let a = "._mbt_js_a.txt"
  let b = "._mbt_js_b.txt"
  let c = "._mbt_js_c.txt"
  let dir = "._mbt_js_d"
  try {
    @NodeFs.unlink_sync(a)
  } catch {
    _ => ()
  }
  try {
    @NodeFs.unlink_sync(b)
  } catch {
    _ => ()
  }
  try {
    @NodeFs.unlink_sync(c)
  } catch {
    _ => ()
  }
  try {
    @NodeFs.rmdir_sync(dir)
  } catch {
    _ => ()
  }
  @NodeFs.write_file_sync(a, "hi")
  ignore(@NodeFs.stat_sync(a))
  @NodeFs.copy_file_sync(a, b)
  @NodeFs.rename_sync(b, c)
  @NodeFs.unlink_sync(c)
  @NodeFs.rm_sync(a)
  @NodeFs.mkdir_sync(dir)
  let names = @NodeFs.readdir_sync(".")
  let mut found = false
  for n in names {
    if n == "._mbt_js_d" {
      found = true
    }
  }
  assert_true(found)
  @NodeFs.rmdir_sync(dir)
}

///|
test "create_read_stream and watch exist" {
  ignore(@NodeFs.create_read_stream)
  let watcher = @NodeFs.watch("moon.mod")
  watcher.close()
}

///|
test "openSync readSync writeSync constants" {
  let fd = @NodeFs.open_sync("moon.mod", "r")
  let buf = FixedArray::make(8, b'\x00')
  let nread = @NodeFs.read_sync(fd, buf)
  assert_true(nread > 0)
  assert_true(buf[0] != b'\x00')
  @NodeFs.close_sync(fd)
  let path = "._mbt_js_fd.bin"
  try {
    @NodeFs.unlink_sync(path)
  } catch {
    _ => ()
  }
  let wfd = @NodeFs.open_sync(path, "w")
  ignore(@NodeFs.write_sync(wfd, b"ok"))
  @NodeFs.close_sync(wfd)
  @NodeFs.append_file_sync(path, "!")
  @NodeFs.unlink_sync(path)
  ignore(@NodeFs.constants())
  @NodeFs.access_sync("moon.mod")
  ignore(@NodeFs.realpath_sync("moon.mod"))
  ignore(@NodeFs.lstat_sync("moon.mod"))
  let tmp = @NodeFs.mkdtemp_sync("._mbt_js_")
  ignore(@NodeFs.chmod_sync(tmp, 0o755))
  @NodeFs.rmdir_sync(tmp)
}
///|
test "feature detection: Node built-ins present under Node" {
  assert_true(@NodeFs.is_available())
  assert_true(@NodeFs.exists_sync("."))
}

///|
test "read_file_sync returns real String and read_file_sync_bytes returns Bytes" {
  let path = "._mbt_js_read_sync.txt"
  @NodeFs.write_file_sync(path, "hello moonbit")
  let s = @NodeFs.read_file_sync(path)
  assert_eq(s, "hello moonbit")
  assert_true(s.contains("moonbit"))
  assert_eq(s.length(), 13)
  let bs = @NodeFs.read_file_sync_bytes(path)
  assert_eq(bs, b"hello moonbit")
  @NodeFs.unlink_sync(path)
}
