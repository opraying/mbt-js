///|
/// Write `Bytes` to this `ServerResponse`.
/// Docs: https://nodejs.org/api/http.html
pub fn ServerResponse::write_bytes(
  self : ServerResponse,
  data : Bytes,
) -> Bool raise @JsRuntime.JsError {
  self.write(@JsRuntime.bytes_to_uint8_array(data))
}

///|
/// End this `ServerResponse` with `Bytes`.
/// Docs: https://nodejs.org/api/http.html
pub fn ServerResponse::end_bytes(
  self : ServerResponse,
  data : Bytes,
) -> ServerResponse raise @JsRuntime.JsError {
  @JsRuntime.from_any(self.end(chunk=@JsRuntime.bytes_to_uint8_array(data)))
}

///|
/// Drain the entire `IncomingMessage` request/response body as `Bytes`
/// using its async iterator (`[Symbol.asyncIterator]`).
/// Docs: https://nodejs.org/api/http.html
pub async fn IncomingMessage::read_body_bytes(
  self : IncomingMessage,
) -> Bytes raise @JsRuntime.JsError {
  let chunks : Array[Bytes] = []
  let raw = self.as_any()
  while @JsRuntime.async_iter_next(raw) is Some(chunk) {
    let bs = @JsRuntime.bytes_from_uint8_array(chunk) catch {
      _ => @JsRuntime.bytes_from_array_buffer(chunk)
    }
    chunks.push(bs)
  }
  @JsRuntime.concat_bytes(chunks)
}
