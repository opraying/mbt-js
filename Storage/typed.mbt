///|
/// All keys currently stored in `localStorage`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn local_storage_keys() -> Array[String] raise @JsRuntime.JsError {
  let n = local_storage_length()
  let out : Array[String] = []
  for i in 0..<n {
    if local_storage_key(i) is Some(k) {
      out.push(k)
    }
  }
  out
}

///|
/// All keys currently stored in `sessionStorage`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn session_storage_keys() -> Array[String] raise @JsRuntime.JsError {
  let n = session_storage_length()
  let out : Array[String] = []
  for i in 0..<n {
    if session_storage_key(i) is Some(k) {
      out.push(k)
    }
  }
  out
}
