///|
async test "read_file moon.mod" {
  let text = @NodeFsPromises.read_file("moon.mod")
  assert_true(text.length() > 0)
  assert_true(text.contains("opraying/js"))
  let raw = @NodeFsPromises.read_file_bytes("moon.mod")
  assert_eq(raw.length(), text.length())
}

///|
async test "access appendFile unlink smoke" {
  let path = "mbt-js-fs-promises-p6.txt"
  @NodeFsPromises.write_file(path, "a")
  @NodeFsPromises.append_file(path, "b")
  @NodeFsPromises.access(path)
  let got = @NodeFsPromises.read_file(path)
  assert_eq(got, "ab")
  assert_true(got.contains("ab"))
  ignore(@NodeFsPromises.lstat(path))
  ignore(@NodeFsPromises.realpath(path))
  try {
    @NodeFsPromises.chmod(path, 420)
  } catch {
    _ => ()
  }
  @NodeFsPromises.unlink(path)
  let dir = @NodeFsPromises.mkdtemp("mbt-js-p14-")
  try {
    @NodeFsPromises.rmdir(dir)
  } catch {
    _ => ()
  }
}
