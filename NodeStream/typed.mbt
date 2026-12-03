///|
/// - **Overlay**: raii-async
/// Create a `Readable` stream backed by `data` (via a closed `PassThrough`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/stream.html
pub fn Readable::from_bytes(data : Bytes) -> Readable raise @JsRuntime.JsError {
  let pt = PassThrough::new()
  ignore(pt.as_any().call("end", [@JsRuntime.bytes_to_uint8_array(data)]))
  pt.as_readable()
}

///|
/// Drain all chunks from this `Readable` stream using its async iterator
/// (`[Symbol.asyncIterator]`) and return them as `Bytes`.
/// Docs: https://nodejs.org/api/stream.html
pub async fn Readable::to_bytes(
  self : Readable,
) -> Bytes raise @JsRuntime.JsError {
  let chunks : Array[Bytes] = []
  let raw = self.as_any()
  while @JsRuntime.async_iter_next(raw) is Some(chunk) {
    chunks.push(@JsRuntime.bytes_from_chunk(chunk))
  }
  @JsRuntime.concat_bytes(chunks)
}

///|
/// Write `Bytes` to this `Writable` stream.
/// Docs: https://nodejs.org/api/stream.html
pub fn Writable::write_bytes(
  self : Writable,
  data : Bytes,
) -> Bool raise @JsRuntime.JsError {
  self.write(data)
}

///|
/// Write a UTF-8 `String` chunk to this `Writable` stream.
/// Docs: https://nodejs.org/api/stream.html
pub fn Writable::write_text(
  self : Writable,
  text : String,
) -> Bool raise @JsRuntime.JsError {
  self.write(text)
}

///|
/// Upcast this `PassThrough` to `Readable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn PassThrough::as_readable(self : PassThrough) -> Readable {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Upcast this `PassThrough` to `Writable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn PassThrough::as_writable(self : PassThrough) -> Writable {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Write `Bytes` to this `PassThrough` stream.
/// Docs: https://nodejs.org/api/stream.html
pub fn PassThrough::write_bytes(
  self : PassThrough,
  data : Bytes,
) -> Bool raise @JsRuntime.JsError {
  self.write(data)
}

///|
/// Write a UTF-8 `String` chunk to this `PassThrough` stream.
/// Docs: https://nodejs.org/api/stream.html
pub fn PassThrough::write_text(
  self : PassThrough,
  text : String,
) -> Bool raise @JsRuntime.JsError {
  self.write(text)
}

///|
/// Drain all chunks from this `PassThrough` stream as `Bytes`.
/// Docs: https://nodejs.org/api/stream.html
pub async fn PassThrough::to_bytes(
  self : PassThrough,
) -> Bytes raise @JsRuntime.JsError {
  self.as_readable().to_bytes()
}

///|
/// Upcast this `Transform` to `Readable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn Transform::as_readable(self : Transform) -> Readable {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Upcast this `Transform` to `Writable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn Transform::as_writable(self : Transform) -> Writable {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Upcast this `Duplex` to `Readable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn Duplex::as_readable(self : Duplex) -> Readable {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Upcast this `Duplex` to `Writable`.
/// Docs: https://nodejs.org/api/stream.html
pub fn Duplex::as_writable(self : Duplex) -> Writable {
  @JsRuntime.from_any(self.as_any())
}
