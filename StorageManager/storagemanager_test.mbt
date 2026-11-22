///|
async test "navigator.storage skipped when missing" {
  let nav = @JsRuntime.global_this().get("navigator")
  if @JsRuntime.is_undefined(nav) || @JsRuntime.is_undefined(nav.get("storage")) {
    ()
  } else {
    ignore(@StorageManager.estimate())
    let dir = @StorageManager.get_directory()
    ignore(dir.name())
    try {
      ignore(dir.get_directory_handle("mbt-js-opfs-dir"))
    } catch {
      _ => ()
    }
    let fh = dir.get_file_handle("mbt-js-opfs.txt")
    let w = fh.create_writable()
    w.write(@JsRuntime.any("hi"))
    w.close()
    try {
      let h = fh.create_sync_access_handle()
      ignore(h.get_size())
      ignore(h.read(FixedArray::make(1, b'\x00')))
      ignore(h.write(b"x"))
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
