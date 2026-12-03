///|
/// - **Overlay**: raii-async
/// View this `BunFile` as a `@Blob.Blob` (on Bun, `BunFile` extends `Blob`).
/// Docs: https://bun.sh/docs/api/file-io
pub fn BunFile::as_blob(self : BunFile) -> @Blob.Blob {
  @JsRuntime.from_any(self.as_any())
}

///|
/// Write UTF-8 text to a file path via `Bun.write(path, data)`, returning bytes written.
/// Docs: https://bun.sh/docs/api/file-io#writing-files-bun-write
pub async fn write_text(
  path : String,
  data : String,
) -> Double raise @JsRuntime.JsError {
  require_available()
  let bun = @JsRuntime.global_this().get("Bun")
  let p : @JsRuntime.Promise[Double] = bun
    .call_method("write", [@JsRuntime.any(path), @JsRuntime.any(data)])
    .cast()
  p.wait()
}

///|
/// Write `Bytes` to a `BunFile` destination via `Bun.write(file, data)`.
/// Docs: https://bun.sh/docs/api/file-io#writing-files-bun-write
pub async fn write_file_bytes(
  file : BunFile,
  data : Bytes,
) -> Double raise @JsRuntime.JsError {
  require_available()
  let bun = @JsRuntime.global_this().get("Bun")
  let p : @JsRuntime.Promise[Double] = bun
    .call_method("write", [file.as_any(), @JsRuntime.bytes_to_uint8_array(data)])
    .cast()
  p.wait()
}

///|
/// Write UTF-8 text to a `BunFile` destination via `Bun.write(file, data)`.
/// Docs: https://bun.sh/docs/api/file-io#writing-files-bun-write
pub async fn write_file_text(
  file : BunFile,
  data : String,
) -> Double raise @JsRuntime.JsError {
  require_available()
  let bun = @JsRuntime.global_this().get("Bun")
  let p : @JsRuntime.Promise[Double] = bun
    .call_method("write", [file.as_any(), @JsRuntime.any(data)])
    .cast()
  p.wait()
}

///|
/// Read an environment variable from `Bun.env` (`None` if unset).
/// Docs: https://bun.sh/docs/runtime/env
pub fn env_get(key : String) -> String? raise @JsRuntime.JsError {
  @JsRuntime.identity_option(env().get(key))
}

///|
/// Set an environment variable on `Bun.env`.
/// Docs: https://bun.sh/docs/runtime/env
pub fn env_set(key : String, value : String) -> Unit raise @JsRuntime.JsError {
  env().set_prop_safe(key, @JsRuntime.any(value))
}

///|
/// Start a typed HTTP server with `Bun.serve` using a synchronous `@Fetch.Request` handler.
/// Docs: https://bun.sh/docs/api/http
pub fn serve_fetch(
  handler : (@Fetch.Request, BunServer) -> @Fetch.Response,
  port? : Int32,
  hostname? : String,
  development? : Bool,
  reuse_port? : Bool,
  idle_timeout? : Int32,
) -> BunServer raise @JsRuntime.JsError {
  let opts = @JsRuntime.new_object()
  opts.set_prop_safe("fetch", @JsRuntime.from_fn2(handler))
  if port is Some(v) {
    opts.set_prop_safe("port", @JsRuntime.any(v))
  }
  if hostname is Some(v) {
    opts.set_prop_safe("hostname", @JsRuntime.any(v))
  }
  if development is Some(v) {
    opts.set_prop_safe("development", @JsRuntime.any(v))
  }
  if reuse_port is Some(v) {
    opts.set_prop_safe("reusePort", @JsRuntime.any(v))
  }
  if idle_timeout is Some(v) {
    opts.set_prop_safe("idleTimeout", @JsRuntime.any(v))
  }
  serve(opts)
}

///|
/// Start a typed HTTP server with `Bun.serve` using an `async` `@Fetch.Request` handler.
/// Docs: https://bun.sh/docs/api/http
pub fn serve_fetch_async(
  handler : async (@Fetch.Request, BunServer) -> @Fetch.Response,
  port? : Int32,
  hostname? : String,
  development? : Bool,
  reuse_port? : Bool,
  idle_timeout? : Int32,
) -> BunServer raise @JsRuntime.JsError {
  let opts = @JsRuntime.new_object()
  let js_handler = @JsRuntime.from_fn2(fn(
    req : @Fetch.Request,
    srv : BunServer,
  ) {
    @JsRuntime.from_async(async fn() { handler(req, srv) })
  })
  opts.set_prop_safe("fetch", js_handler)
  if port is Some(v) {
    opts.set_prop_safe("port", @JsRuntime.any(v))
  }
  if hostname is Some(v) {
    opts.set_prop_safe("hostname", @JsRuntime.any(v))
  }
  if development is Some(v) {
    opts.set_prop_safe("development", @JsRuntime.any(v))
  }
  if reuse_port is Some(v) {
    opts.set_prop_safe("reusePort", @JsRuntime.any(v))
  }
  if idle_timeout is Some(v) {
    opts.set_prop_safe("idleTimeout", @JsRuntime.any(v))
  }
  serve(opts)
}

///|
let utf8_decoder : Ref[@Encoding.TextDecoder?] = { val: None, }

///|
fn default_utf8_decoder() -> @Encoding.TextDecoder raise @JsRuntime.JsError {
  match utf8_decoder.val {
    Some(dec) => dec
    None => {
      let dec = @Encoding.TextDecoder::new()
      utf8_decoder.val = Some(dec)
      dec
    }
  }
}

///|
/// Decode `SyncSubprocess.stdout` as UTF-8 text.
/// Docs: https://bun.sh/docs/api/spawn
pub fn SyncSubprocess::stdout_text(
  self : SyncSubprocess,
) -> String raise @JsRuntime.JsError {
  default_utf8_decoder().decode(input=self.stdout())
}

///|
/// Decode `SyncSubprocess.stderr` as UTF-8 text.
/// Docs: https://bun.sh/docs/api/spawn
pub fn SyncSubprocess::stderr_text(
  self : SyncSubprocess,
) -> String raise @JsRuntime.JsError {
  default_utf8_decoder().decode(input=self.stderr())
}

///|
/// Drain `Subprocess.stdout` as UTF-8 text (empty string when `stdout` is unset).
/// Docs: https://bun.sh/docs/api/spawn
pub async fn Subprocess::stdout_text(
  self : Subprocess,
) -> String raise @JsRuntime.JsError {
  match self.stdout() {
    Some(s) => readable_stream_to_text(s)
    None => ""
  }
}

///|
/// Drain `Subprocess.stderr` as UTF-8 text (empty string when `stderr` is unset).
/// Docs: https://bun.sh/docs/api/spawn
pub async fn Subprocess::stderr_text(
  self : Subprocess,
) -> String raise @JsRuntime.JsError {
  match self.stderr() {
    Some(s) => readable_stream_to_text(s)
    None => ""
  }
}

///|
/// Synchronously collect all matched paths from `Glob.scanSync` into an `Array[String]`.
/// Docs: https://bun.sh/docs/api/glob
pub fn Glob::scan_files_sync(
  self : Glob,
  cwd? : String,
  dot? : Bool,
  absolute? : Bool,
  only_files? : Bool,
  follow_symlinks? : Bool,
) -> Array[String] raise @JsRuntime.JsError {
  let iter_obj = self.scan_sync(
    cwd?,
    dot?,
    absolute?,
    only_files?,
    follow_symlinks?,
  )
  let it : Iter[String] = @JsRuntime.iter_of(iter_obj)
  it.to_array()
}

///|
/// Compute the digest of this `CryptoHasher` encoded as a string (e.g. `"hex"`, `"base64"`).
/// Docs: https://bun.sh/docs/api/hashing#bun-cryptohasher
pub fn CryptoHasher::digest_encoding(
  self : CryptoHasher,
  encoding : String,
) -> String raise @JsRuntime.JsError {
  self.as_any().call_method("digest", [@JsRuntime.any(encoding)]).cast()
}

///|
/// Hash UTF-8 text with this `CryptoHasher`, returning `self` for chaining.
/// Docs: https://bun.sh/docs/api/hashing#bun-cryptohasher
pub fn CryptoHasher::update_text(
  self : CryptoHasher,
  input : String,
) -> CryptoHasher raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    self.as_any().call_method("update", [@JsRuntime.any(input)]),
  )
}

///|
/// Write UTF-8 text into this `FileSink`, returning bytes written/queued.
/// Docs: https://bun.sh/docs/api/file-io#incremental-writing-filesink
pub fn FileSink::write_text(
  self : FileSink,
  text : String,
) -> Double raise @JsRuntime.JsError {
  self.as_any().call_method("write", [@JsRuntime.any(text)]).cast()
}

///|
/// Parse and format a CSS/hex/rgb color string with `Bun.color(input, format)`
/// (`"hex"` by default; returns `None` if `input` is not a valid color).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/color
pub fn color(
  input : String,
  format? : String,
) -> String? raise @JsRuntime.JsError {
  require_available()
  let bun = @JsRuntime.global_this().get("Bun")
  let fmt = format.unwrap_or("hex")
  let raw = bun.call_method("color", [
    @JsRuntime.any(input),
    @JsRuntime.any(fmt),
  ])
  if @JsRuntime.is_nullish(raw) {
    None
  } else if @JsRuntime.js_typeof(raw) == "string" {
    Some(raw.cast())
  } else {
    Some(@JsRuntime.global_this().call("String", [raw]).cast())
  }
}

///|
/// Memory-map `path` with `Bun.mmap` and return an immutable snapshot as `Bytes`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/utils#bun-mmap
pub fn mmap_bytes(
  path : String,
  offset? : Double,
  size? : Double,
) -> Bytes raise @JsRuntime.JsError {
  require_available()
  let bun = @JsRuntime.global_this().get("Bun")
  let view = if offset is Some(_) || size is Some(_) {
    let opts = @JsRuntime.new_object()
    if offset is Some(v) {
      opts.set_prop_safe("offset", @JsRuntime.any(v))
    }
    if size is Some(v) {
      opts.set_prop_safe("size", @JsRuntime.any(v))
    }
    bun.call_method("mmap", [@JsRuntime.any(path), opts])
  } else {
    bun.call_method("mmap", [@JsRuntime.any(path)])
  }
  @JsRuntime.bytes_from_uint8_array(view)
}

///|
/// Start a typed HTTP + WebSocket server via `Bun.serve`.
/// `upgrade_fetch` receives `(req, server)`: return `None` when `server.upgrade(req)`
/// succeeds, or `Some(Response)` to respond normally over HTTP.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/websockets
pub fn serve_websocket(
  upgrade_fetch : (@Fetch.Request, BunServer) -> @Fetch.Response?,
  on_message~ : (ServerWebSocket, @JsRuntime.Any) -> Unit,
  on_open? : (ServerWebSocket) -> Unit,
  on_close? : (ServerWebSocket, Int32, String) -> Unit,
  port? : Int32,
  hostname? : String,
  idle_timeout? : Int32,
) -> BunServer raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  let js_fetch = @JsRuntime.from_fn2(fn(req : @Fetch.Request, srv : BunServer) {
    match upgrade_fetch(req, srv) {
      Some(resp) => resp.as_any()
      None => @JsRuntime.undefined()
    }
  })
  let ws = @JsRuntime.new_object()
  ws.set_prop_safe("message", @JsRuntime.from_fn2(on_message))
  if on_open is Some(cb) {
    ws.set_prop_safe("open", @JsRuntime.from_fn1(cb))
  }
  if on_close is Some(cb) {
    ws.set_prop_safe(
      "close",
      @JsRuntime.from_fn3(fn(
        sock : ServerWebSocket,
        code : @JsRuntime.Any,
        reason : String,
      ) {
        cb(sock, @JsRuntime.to_int32(code), reason)
      }),
    )
  }
  opts.set_prop_safe("fetch", js_fetch)
  opts.set_prop_safe("websocket", ws)
  if port is Some(v) {
    opts.set_prop_safe("port", @JsRuntime.any(v))
  }
  if hostname is Some(v) {
    opts.set_prop_safe("hostname", @JsRuntime.any(v))
  }
  if idle_timeout is Some(v) {
    opts.set_prop_safe("idleTimeout", @JsRuntime.any(v))
  }
  serve(opts)
}
