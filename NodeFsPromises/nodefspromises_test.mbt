///|
async test "read_file moon.mod" {
  let text = @NodeFsPromises.read_file("moon.mod")
  assert_true(text.length() > 0)
}

///|
async test "access appendFile unlink smoke" {
  let path = "mbt-js-fs-promises-p6.txt"
  @NodeFsPromises.write_file(path, "a")
  @NodeFsPromises.append_file(path, "b")
  @NodeFsPromises.access(path)
  assert_true(@NodeFsPromises.read_file(path).length() > 0)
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
