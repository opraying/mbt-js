///|
/// - **Overlay**: raii-async
/// Build a `Headers` object from `(name, value)` pairs.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Headers/Headers
pub fn Headers::from_pairs(
  pairs : ArrayView[(String, String)],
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
  headers? : HeadersInit,
  body? : BodyInit,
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
  headers? : HeadersInit,
  body? : BodyInit,
  signal? : @Abort.AbortSignal,
) -> String raise @JsRuntime.JsError {
  let resp = fetch(input, method_?, headers?, body?, signal?)
  resp.text()
}

///|
fn cancel_reader_silent(
  reader : @Streams.ReadableStreamDefaultReader,
  reason : @JsRuntime.Any,
) -> Unit {
  let p = @JsRuntime.try_sync(fn() { reader.as_any().call("cancel", [reason]) }) catch {
    _ => @JsRuntime.undefined()
  }
  if @JsRuntime.is_object(p) && @JsRuntime.js_typeof(p["catch"]) == "function" {
    ignore(
      @JsRuntime.try_sync(fn() {
        p.call("catch", [@JsRuntime.from_fn1(fn(_ : @JsRuntime.Any) { () })])
      }) catch {
        _ => @JsRuntime.undefined()
      },
    )
  }
}

///|
/// Stream `self.body` incrementally via `ReadableStream.getReader()`, invoking
/// `on_chunk` for each chunk converted from `Uint8Array` / `ArrayBuffer` to
/// `Bytes`. When `signal` aborts before or during reading, cancels the reader
/// via `reader.cancel()` and raises `JsError`. Returns immediately when
/// `self.body` is `None`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Response/body
pub async fn Response::read_body_chunks(
  self : Response,
  on_chunk : (Bytes) -> Unit,
  signal? : @Abort.AbortSignal,
) -> Unit raise @JsRuntime.JsError {
  if signal is Some(sig) {
    sig.throw_if_aborted()
  }
  let stream = match self.body() {
    Some(s) => s
    None => return
  }
  let reader = stream.get_reader()
  let abort_cb : Ref[@Event.EventListener?] = { val: None, }
  if signal is Some(sig) {
    let cb = @Event.EventListener::from_fn0(fn() {
      cancel_reader_silent(reader, sig.reason())
    })
    sig.add_event_listener("abort", cb, once=true) catch {
      _ => ()
    }
    abort_cb.val = Some(cb)
  }
  let cleanup = fn() {
    match (signal, abort_cb.val) {
      (Some(sig), Some(cb)) =>
        sig.remove_event_listener("abort", cb) catch {
          _ => ()
        }
      _ => ()
    }
    reader.release_lock() catch {
      _ => ()
    }
  }
  defer cleanup()
  while true {
    if signal is Some(sig) {
      sig.throw_if_aborted()
    }
    match reader.next() {
      None => {
        if signal is Some(sig) {
          sig.throw_if_aborted()
        }
        break
      }
      Some(chunk) => {
        if signal is Some(sig) {
          sig.throw_if_aborted()
        }
        let bytes = @JsRuntime.bytes_from_uint8_array(chunk) catch {
          _ => @JsRuntime.bytes_from_array_buffer(chunk)
        }
        on_chunk(bytes)
      }
    }
  }
}
