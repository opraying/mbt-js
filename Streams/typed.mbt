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

///|
/// Read the next chunk of this `ReadableStream` as `Bytes`, or `None` at EOF.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStream::next_bytes(
  self : ReadableStream,
) -> Bytes? raise @JsRuntime.JsError {
  match self.next() {
    None => None
    Some(chunk) =>
      Some(
        @JsRuntime.bytes_from_uint8_array(chunk) catch {
          _ => @JsRuntime.bytes_from_array_buffer(chunk)
        },
      )
  }
}

///|
/// Drain all byte chunks from this `ReadableStream` into a single `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStream
pub async fn ReadableStream::collect_bytes(
  self : ReadableStream,
) -> Bytes raise @JsRuntime.JsError {
  let chunks : Array[Bytes] = []
  while self.next_bytes() is Some(chunk) {
    chunks.push(chunk)
  }
  @JsRuntime.concat_bytes(chunks)
}

///|
/// Create a `ReadableStream` that yields `data` as a single `Uint8Array` chunk
/// and closes.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStream/ReadableStream
pub fn ReadableStream::from_bytes(
  data : Bytes,
) -> ReadableStream raise @JsRuntime.JsError {
  let underlying = @JsRuntime.from_entries([
    (
      "start",
      @JsRuntime.from_fn1(fn(ctrl : ReadableStreamDefaultController) {
        try {
          if data.length() > 0 {
            ctrl.enqueue(chunk=@JsRuntime.bytes_to_uint8_array(data))
          }
          ctrl.close()
        } catch {
          _ => ()
        }
      }),
    ),
  ])
  ReadableStream::new(underlying_source=underlying)
}
