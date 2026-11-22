///|
/// Build a `Headers` object from `(name, value)` pairs.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Headers/Headers
pub fn Headers::from_pairs(
  pairs : Array[(String, String)],
) -> Headers raise @JsRuntime.JsError {
  let h = Headers::new()
  for pair in pairs {
    let (k, v) = pair
    h.append(k, v)
  }
  h
}

///|
/// Collect all `(name, value)` entries of this `Headers` into an array.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Headers/entries
pub fn Headers::to_pairs(self : Headers) -> Array[(String, String)] {
  self.iter2().to_array()
}

///|
/// Fetch `input` and read the response body as `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/fetch
pub async fn fetch_bytes(
  input : String,
  method_? : String,
  headers? : @JsRuntime.Any,
  body? : @JsRuntime.Any,
  signal? : @Abort.AbortSignal,
) -> Bytes raise @JsRuntime.JsError {
  let resp = fetch(input, method_?, headers?, body?, signal?)
  resp.bytes()
}

///|
/// Fetch `input` and read the response body as UTF-8 `String`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/fetch
pub async fn fetch_text(
  input : String,
  method_? : String,
  headers? : @JsRuntime.Any,
  body? : @JsRuntime.Any,
  signal? : @Abort.AbortSignal,
) -> String raise @JsRuntime.JsError {
  let resp = fetch(input, method_?, headers?, body?, signal?)
  resp.text()
}
