///|
/// A tour of the everyday JS-host habits: fetch, streams, Web Crypto,
/// timeouts, abort, and feature detection. Runs offline (data: URLs) on any
/// supported host: `moon run examples/showcase --target js` (Node), or the
/// built `.js` under Bun / Deno.

///|
fn hex(bytes : Bytes) -> String {
  let digits = "0123456789abcdef"
  let sb = StringBuilder()
  for b in bytes {
    sb.write_char(digits[b.to_int() >> 4].unsafe_to_char())
    sb.write_char(digits[b.to_int() & 15].unsafe_to_char())
  }
  sb.to_string()
}

///|
/// Errors are classified, never string-matched.
fn describe(e : @JsRuntime.JsError) -> String {
  if e.is_cancelled() {
    "cancelled"
  } else if e.is_timeout() {
    "timed out"
  } else if e.is_unavailable() {
    "unavailable"
  } else {
    "\{e.domain()} (\{e.code()}): \{e.message()}"
  }
}

///|
async fn tour() -> Unit raise @JsRuntime.JsError {
  // fetch (offline data: URL) and the body as bytes
  let body = @Fetch.fetch("data:text/plain,hello%20showcase").bytes()
  println("fetch: \{body.length()} bytes")

  // streams: async iteration with next()
  let rs_ctor = @JsRuntime.global_this().get("ReadableStream")
  let stream = if !@JsRuntime.is_undefined(rs_ctor) &&
    !@JsRuntime.is_undefined(rs_ctor.get("from")) {
    @Streams.ReadableStream::from(@JsRuntime.json_parse("[\"a\",\"b\",\"c\"]"))
  } else {
    let underlying = @JsRuntime.from_entries([
      (
        "start",
        @JsRuntime.from_fn1(fn(
          ctrl : @Streams.ReadableStreamDefaultController,
        ) {
          try {
            ctrl.enqueue(chunk=@JsRuntime.any("a"))
            ctrl.enqueue(chunk=@JsRuntime.any("b"))
            ctrl.enqueue(chunk=@JsRuntime.any("c"))
            ctrl.close()
          } catch {
            _ => ()
          }
        }),
      ),
    ])
    @Streams.ReadableStream::new(underlying_source=underlying)
  }
  let chunks : Array[String] = []
  while stream.next() is Some(chunk) {
    chunks.push(chunk.cast())
  }
  println("stream: \{chunks.join(",")}")

  // Web Crypto
  let data = @Encoding.TextEncoder::new().encode(input="abc")
  let digest = @Crypto.crypto().subtle().digest("SHA-256", data)
  println("sha256(abc): \{hex(digest)}")

  // with_timeout_ms: None and the slow operation is cancelled
  match
    @JsRuntime.with_timeout_ms(20, async fn() {
      @JsRuntime.sleep_ms(1000)
      "late"
    }) {
    Some(v) => println("timeout: unexpected \{v}")
    None => println("timeout: none after 20 ms")
  }

  // with_timeout: raises a JsError with is_timeout()
  let timed = try
    @JsRuntime.with_timeout(20, async fn() {
      @Fetch.fetch("data:,x", signal=@Abort.AbortSignal::timeout(1000)).text()
      |> ignore
      @JsRuntime.sleep_ms(1000)
    })
  catch {
    e => describe(e)
  } noraise {
    _ => "finished"
  }
  println("with_timeout: \{timed}")

  // abort: an aborted signal rejects fetch with AbortError
  let controller = @Abort.AbortController::new()
  controller.abort()
  let aborted = @Fetch.fetch("data:,x", signal=controller.signal()).text() catch {
    e => describe(e)
  }
  println("abort: \{aborted}")

  // feature detection: present vs absent APIs on this host
  println(
    "feature: NodeFs=\{@NodeFs.is_available()} IndexedDB=\{@IndexedDB.is_available()} has_raf=\{@JsRuntime.has_animation_frame()} Geometry=\{@Geometry.is_available()} Dom=\{@Dom.is_available()} Css=\{@Css.is_available()} UiEvent=\{@UiEvent.is_available()} Canvas=\{@Canvas.is_available()} Window=\{@Window.is_available()} WebGL=\{@WebGL.is_available()} WebGPU=\{@WebGPU.is_available()} WebAudio=\{@WebAudio.is_available()}",
  )
  if !@IndexedDB.is_available() {
    let e = try {
      ignore(@IndexedDB.open("showcase"))
      "opened"
    } catch {
      e => describe(e)
    }
    println("feature: IndexedDB.open -> \{e}")
  }
  if !@Dom.is_available() {
    let e = try {
      ignore(@Dom.Document::new())
      "opened"
    } catch {
      e => describe(e)
    }
    println("feature: Dom.Document::new -> \{e}")
  }
}

///|
async fn main {
  tour() catch {
    e => abort("showcase failed: \{e}")
  }
  println("showcase: ok")
}
