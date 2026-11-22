///|
/// The next chunk of this stream, or `None` once it is done (S6: async
/// iteration). The first call takes the stream's default reader (locking the
/// stream, like `for await`) and later calls reuse it.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStream::next(
  self : ReadableStream,
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  let raw = self.as_any()
  let key = "__mbt_js_reader"
  let reader : ReadableStreamDefaultReader = match
    @JsRuntime.identity_option(raw[key]) {
    Some(r) => @JsRuntime.from_any(r)
    None => {
      let r = self.get_reader()
      raw[key] = r.as_any()
      r
    }
  }
  reader.next()
}

///|
/// `read()` as an option: `Some(chunk)`, or `None` when the stream is done.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStreamDefaultReader::next(
  self : ReadableStreamDefaultReader,
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  let r = self.read()
  let done : Bool = r["done"].cast()
  if done {
    None
  } else {
    Some(r["value"])
  }
}
