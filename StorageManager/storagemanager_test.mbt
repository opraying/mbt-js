///|
async test "navigator.storage skipped when missing" {
  let nav = @JsRuntime.global_this().get("navigator")
  if @JsRuntime.is_undefined(nav) || @JsRuntime.is_undefined(nav.get("storage")) {
    ()
  } else {
    ignore(@StorageManager.estimate())
    let est = @StorageManager.estimate_typed()
    assert_true(est.usage >= 0.0 && est.quota >= 0.0)
    ignore(@StorageManager.persisted())
    ignore(@StorageManager.persist())
    let dir = @StorageManager.get_directory()
    ignore(dir.name())
    try {
      ignore(dir.get_directory_handle("mbt-js-opfs-dir", create=true))
    } catch {
      _ => ()
    }
    let fh = dir.get_file_handle("mbt-js-opfs.txt", create=true)
    ignore(dir.entries_async())
    ignore(dir.resolve(fh.as_any()))
    let file = fh.get_file()
    ignore(file.last_modified())
    let w = fh.create_writable()
    w.write(@JsRuntime.any("hi"))
    w.write_bytes(b"ok")
    w.seek(0.0)
    w.truncate(2.0)
    w.close()
    let w2 = fh.create_writable()
    w2.abort()
    try {
      let h = fh.create_sync_access_handle()
      ignore(h.get_size())
      ignore(h.read(FixedArray::make(1, b'\x00'), at=0.0))
      ignore(h.write(b"x", at=0.0))
      h.flush()
      h.truncate(0.0)
      h.close()
    } catch {
      _ => ()
    }
    ignore(dir.remove_entry("mbt-js-opfs.txt", recursive=true))
    let _h : @StorageManager.FileSystemSyncAccessHandle? = None
  }
}
