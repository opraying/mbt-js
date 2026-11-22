///|
/// Storage quota and usage returned by `StorageManager::estimate_typed()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/estimate
#derive(Eq)
pub(all) struct StorageEstimate {
  usage : Double
  quota : Double
}

///|
pub extend StorageEstimate with Eq::{equal, not_equal}

///|
/// Calls `navigator.storage.estimate()` and extracts `usage` and `quota`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/estimate
pub async fn estimate_typed() -> StorageEstimate raise @JsRuntime.JsError {
  let raw = estimate()
  let usage : Double = match @JsRuntime.identity_option(raw["usage"]) {
    Some(u) => u
    None => 0.0
  }
  let quota : Double = match @JsRuntime.identity_option(raw["quota"]) {
    Some(q) => q
    None => 0.0
  }
  { usage, quota }
}

///|
/// Collect all `(name, kind)` entries of this directory via its async
/// iterator (`[Symbol.asyncIterator]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/FileSystemDirectoryHandle/entries
pub async fn FileSystemDirectoryHandle::entries_async(
  self : FileSystemDirectoryHandle,
) -> Array[(String, String)] raise @JsRuntime.JsError {
  let out : Array[(String, String)] = []
  let iterable = self.as_any()
  while @JsRuntime.async_iter_next(iterable) is Some(entry) {
    let name : String = entry.get_index(0).cast()
    let handle = entry.get_index(1)
    let kind : String = handle.get("kind").cast()
    out.push((name, kind))
  }
  out
}

///|
/// Write `Bytes` to this `FileSystemWritableFileStream`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/FileSystemWritableFileStream/write
pub async fn FileSystemWritableFileStream::write_bytes(
  self : FileSystemWritableFileStream,
  data : Bytes,
) -> Unit raise @JsRuntime.JsError {
  self.write(@JsRuntime.bytes_to_uint8_array(data))
}
