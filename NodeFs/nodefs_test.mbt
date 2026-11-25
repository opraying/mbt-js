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

///|
test "NodeFs Stats, Dirent, recursive mkdir/rm, bytes write/append, symlink, truncate, utimes, watcher" {
  let root = "._mbt_js_web03_fs"
  try {
    @NodeFs.rm_sync(root, recursive=true, force=true)
  } catch {
    _ => ()
  }
  let nested = "\{root}/a/b"
  @NodeFs.mkdir_sync(nested, recursive=true)
  let f = "\{nested}/data.bin"
  @NodeFs.write_file_sync_bytes(f, b"ab")
  @NodeFs.append_file_sync_bytes(f, b"cd")
  assert_eq(@NodeFs.read_file_sync_bytes(f), b"abcd")
  @NodeFs.truncate_sync(f, len=3.0)
  assert_eq(@NodeFs.read_file_sync_bytes(f), b"abc")
  @NodeFs.utimes_sync(f, 1000.0, 2000.0)
  let st = @NodeFs.stat_sync_typed(f)
  assert_eq(st.size(), 3.0)
  assert_true(st.is_file())
  assert_false(st.is_directory())
  assert_false(st.is_symbolic_link())
  assert_true(st.mtime_ms() > 0.0)
  assert_true(st.atime_ms() > 0.0)
  assert_true(st.birthtime_ms() >= 0.0)
  assert_true(st.mode() > 0)
  let link = "\{nested}/link.bin"
  @NodeFs.symlink_sync("data.bin", link)
  assert_eq(@NodeFs.readlink_sync(link), "data.bin")
  let lst = @NodeFs.lstat_sync_typed(link)
  assert_true(lst.is_symbolic_link())
  let entries = @NodeFs.readdir_entries_sync(nested)
  assert_eq(entries.length(), 2)
  let mut saw_file = false
  for ent in entries {
    if ent.name() == "data.bin" {
      assert_true(ent.is_file())
      assert_false(ent.is_directory())
      saw_file = true
    }
  }
  assert_true(saw_file)
  let watcher = @NodeFs.watch(f)
  let sub = watcher.on_change(fn(_ev, _name) { () })
  assert_true(sub.is_active())
  sub.cancel()
  assert_false(sub.is_active())
  watcher.close()
  let globbed = @NodeFs.glob_sync("*.mbt", cwd="NodeFs")
  assert_true(globbed.contains("typed.mbt"))
  let cp_dst = "\{root}/copied"
  @NodeFs.cp_sync(nested, cp_dst, recursive=true)
  assert_true(@NodeFs.exists_sync(cp_dst))
  @NodeFs.rm_sync(root, recursive=true, force=true)
  assert_false(@NodeFs.exists_sync(root))
}
