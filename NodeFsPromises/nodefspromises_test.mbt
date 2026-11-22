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

///|
async test "NodeFsPromises bytes, recursive mkdir/rm, Stats, Dirent, symlink, truncate, utimes" {
  let root = "._mbt_js_web03_fsp"
  try {
    @NodeFsPromises.rm(root, recursive=true, force=true)
  } catch {
    _ => ()
  }
  let nested = "\{root}/sub"
  @NodeFsPromises.mkdir(nested, recursive=true)
  let f = "\{nested}/hello.bin"
  @NodeFsPromises.write_file_bytes(f, b"12")
  @NodeFsPromises.append_file_bytes(f, b"34")
  assert_eq(@NodeFsPromises.read_file_bytes(f), b"1234")
  @NodeFsPromises.truncate(f, len=2.0)
  assert_eq(@NodeFsPromises.read_file_bytes(f), b"12")
  @NodeFsPromises.utimes(f, 1000.0, 2000.0)
  let st = @NodeFsPromises.stat_typed(f)
  assert_eq(st.size(), 2.0)
  assert_true(st.is_file())
  let link = "\{nested}/hello.link"
  @NodeFsPromises.symlink("hello.bin", link)
  assert_eq(@NodeFsPromises.readlink(link), "hello.bin")
  let lst = @NodeFsPromises.lstat_typed(link)
  assert_true(lst.is_symbolic_link())
  let entries = @NodeFsPromises.readdir_entries(nested)
  assert_eq(entries.length(), 2)
  @NodeFsPromises.rm(root, recursive=true, force=true)
}
