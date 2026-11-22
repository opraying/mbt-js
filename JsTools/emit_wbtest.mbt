///|
test "zero-arg constructor uses a block body" {
  let w = wb_world_from_file("JsTools/testdata/abort.json")
  let pkg = resolve_package(w, "Abort")
  let src = emit_package_sources(pkg)
  if src.contains("= abort_abortcontroller_new()") {
    fail("zero-arg ctor must not use `= ffi()` (parsed as inline wasm)")
  }
  if !src.contains(
    "pub fn AbortController::new() -> AbortController raise @JsRuntime.JsError {",
  ) {
    fail("missing PascalCase constructor wrapper that raises JsError")
  }
  if !src.contains("abort_abortcontroller_new()") {
    fail("missing constructor FFI call")
  }
}

///|
test "console namespace emits free functions, not a lowercase type" {
  let w = wb_build_ir_world()
  match w.ifaces.get("console") {
    Some(i) =>
      match i.kind {
        Namespace => ()
        Interface | Mixin | Global => fail("console should parse as Namespace")
      }
    None => fail("console missing from IR")
  }
  let pkg = resolve_package(w, "Console")
  let src = emit_package_sources(pkg)
  if src.contains("pub type console") {
    fail("IDL `console` must not become a lowercase MoonBit type")
  }
  if !src.contains("pub fn log(") {
    fail("expected namespace free function log")
  }
  if !src.contains("console.log") {
    fail("expected JS console.log in extern body")
  }
}

///|
test "mbt_type_name capitalizes lowercase IDL names" {
  assert_eq(mbt_type_name("console"), "Console")
  assert_eq(mbt_type_name("AbortController"), "AbortController")
  assert_eq(mbt_type_name("URL"), "URL")
  assert_eq(mbt_type_name("Error"), "ErrorObject")
  assert_eq(escape_mbt_ident("module"), "module_")
  assert_eq(escape_mbt_ident("resume"), "resume_")
  assert_eq(escape_mbt_ident("constructor"), "constructor_")
  assert_eq(to_snake_case("isTTY"), "is_tty")
  assert_eq(to_snake_case("isIPv4"), "is_ipv4")
  assert_eq(to_snake_case("isIPv6"), "is_ipv6")
}

///|
test "Request.method is escaped and FormData overloads are unique" {
  let w = wb_build_ir_world()
  let pkg = resolve_package(w, "Fetch")
  let src = emit_package_sources(pkg)
  if src.contains("pub fn Request::method(") {
    fail("reserved keyword `method` must be escaped")
  }
  if !src.contains("pub fn Request::method_(") {
    fail("expected Request::method_")
  }
  if !src.contains("pub fn FormData::append_blob(") {
    fail("expected FormData::append_blob for the Blob overload")
  }
  if !src.contains("extern \"js\" fn fetch_formdata_append_blob(") {
    fail("expected unique FFI symbol for FormData.append overload")
  }
  if !src.contains("pub fn Headers::new(") {
    fail("expected Headers constructor after dropping optional HeadersInit")
  }
  if !src.contains("pub fn Request::new(") {
    fail("expected Request constructor (RequestInfo → String)")
  }
}

///|
test "Body mixin and global fetch are emitted" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Fetch"))
  if !src.contains("pub async fn Response::text(") {
    fail("expected Response::text from Body mixin")
  }
  if !src.contains("pub async fn fetch(") {
    fail("expected global fetch")
  }
  if !src.contains("raise @JsRuntime.JsError") {
    fail("fetch must raise JsError when the Promise rejects")
  }
  if !src.contains("signal? : @Abort.AbortSignal") {
    fail("fetch must take an optional AbortSignal")
  }
  if !src.contains("run_js_promise") {
    fail("fetch must wait through moonbitlang/async cancellation")
  }
}

///|
test "EventTarget listeners are emitted" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Event"))
  if !src.contains("pub fn EventTarget::add_event_listener(") {
    fail("expected EventTarget.add_event_listener")
  }
  if !src.contains("pub fn EventTarget::remove_event_listener(") {
    fail("expected EventTarget.remove_event_listener")
  }
}

///|
test "URL constructor raises JsError" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Url"))
  if !src.contains("pub fn URL::new(") {
    fail("expected URL constructor")
  }
  if !src.contains("-> URL raise @JsRuntime.JsError") {
    fail("URL constructor must raise JsError")
  }
}

///|
test "Symbol factory is a call, not new" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Symbol"))
  if src.contains("new Symbol") {
    fail("Symbol() throws if constructed with new")
  }
  if !src.contains("Symbol(...__a)") {
    fail("expected Symbol(...__a) factory call")
  }
}

///|
test "Array.from public return is Array" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Array"))
  if src.contains("pub fn from(items : @JsRuntime.Any) -> FixedArray") {
    fail("Array.from must return Array, not FixedArray")
  }
  if !src.contains("pub fn from(items : @JsRuntime.Any) -> Array[@JsRuntime.Any]") {
    fail("expected Array.from -> Array[Any]")
  }
}

///|
test "Object.keys returns Array[String]" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Object"))
  if !src.contains("pub fn Object::keys(value : @JsRuntime.Any) -> Array[String]") {
    fail("Object.keys should convert string[] to Array[String]")
  }
}

///|
test "public APIs wrap FixedArray as Array" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Abort"))
  if src.contains("pub fn AbortSignal::any(signals : FixedArray[AbortSignal])") {
    fail("public AbortSignal.any must take Array, not FixedArray")
  }
  if !src.contains("pub fn AbortSignal::any(signals : Array[AbortSignal])") {
    fail("expected AbortSignal.any(signals : Array[AbortSignal])")
  }
  if !src.contains("FixedArray::from_array(signals[:])") {
    fail("expected Array → FixedArray conversion at the FFI boundary")
  }
}

///|
test "ArrayBuffer-shaped returns coerce to Uint8Array" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Crypto"))
  if !src.contains("new Uint8Array") {
    fail("digest must coerce ArrayBuffer to Uint8Array for Bytes")
  }
}

///|
test "URLPattern constructor takes a String input" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Url"))
  if !src.contains("pub fn URLPattern::new(input : String") {
    fail("expected URLPattern(input : String, baseURL?)")
  }
  if src.contains("pub fn URLPattern::new() -> URLPattern") {
    fail("zero-arg URLPattern constructor should be dropped")
  }
  if !src.contains("new URLPattern(...__a)") {
    fail("expected JS new URLPattern(...__a)")
  }
  if !src.contains("pub fn URLPattern::test_(self : URLPattern, input? : String") {
    fail("expected URLPattern.test_(input?, baseURL?)")
  }
  if !src.contains(".test(input") && !src.contains(".test(...__a)") {
    fail("expected URLPattern.test(input) or test(...__a) omitting trailing null")
  }
}

///|
test "WebAssembly compile unwraps Promise and Module is nested" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "WebAssembly"))
  if !src.contains("pub async fn compile(bytes : Bytes") {
    fail("expected async compile(bytes : Bytes)")
  }
  if src.contains("pub fn compile(") {
    fail("compile must not stay a sync Promise handle")
  }
  if !src.contains("WebAssembly.compile") {
    fail("expected JS WebAssembly.compile")
  }
  if !src.contains("pub async fn instantiate(bytes : Bytes") {
    fail("expected async instantiate(bytes : Bytes)")
  }
  if !src.contains("#external\npub type Module") {
    fail("expected #external pub type Module")
  }
  if !src.contains("new WebAssembly.Module") {
    fail("Module constructor must emit new WebAssembly.Module")
  }
  if src.contains("new Module(") {
    fail("bare new Module() is not a JS global")
  }
  if src.contains("(module : Module") {
    fail("parameter `module` must be escaped to module_")
  }
  if !src.contains("pub type Memory") {
    fail("expected WebAssembly.Memory")
  }
  if !src.contains("pub type Table") {
    fail("expected WebAssembly.Table")
  }
  if !src.contains("pub type Global") {
    fail("expected WebAssembly.Global")
  }
  if !src.contains("new WebAssembly.Memory(...__a)") {
    fail("Memory constructor must flatten MemoryDescriptor")
  }
  if !src.contains("_i.initial") {
    fail("Memory constructor must copy initial onto the descriptor")
  }
  if !src.contains("new WebAssembly.Table(...__a)") {
    fail("Table constructor must pass the descriptor object first")
  }
  if !src.contains("@ArrayBuffer.ArrayBuffer") {
    fail("Memory.buffer must be @ArrayBuffer.ArrayBuffer, not Bytes")
  }
  if !src.contains("pub type Tag") {
    fail("expected WebAssembly.Tag")
  }
  if !src.contains("pub type Exception") {
    fail("expected WebAssembly.Exception")
  }
  if !src.contains("pub type CompileError") {
    fail("expected WebAssembly.CompileError")
  }
  if !src.contains("compileStreaming") {
    fail("expected WebAssembly.compileStreaming")
  }
  if !src.contains("pub async fn compile_streaming(") {
    fail("expected async compile_streaming")
  }
}

///|
test "phase 3 host surfaces emit" {
  let w = wb_build_ir_world()
  let storage = emit_package_sources(resolve_package(w, "Storage"))
  if !storage.contains("pub fn local_storage_get_item(") {
    fail("expected localStorage prefix on get_item")
  }
  if !storage.contains("pub fn session_storage_get_item(") {
    fail("expected sessionStorage prefix on get_item")
  }
  let url = emit_package_sources(resolve_package(w, "Url"))
  if !url.contains("pub fn URL::create_object_url(") {
    fail("expected URL.create_object_url")
  }
  if url.contains("create_object_u_r_l") {
    fail("URL acronym must not split into u_r_l")
  }
  let intl = emit_package_sources(resolve_package(w, "Intl"))
  if !intl.contains("new Intl.DateTimeFormat") {
    fail("expected Intl.DateTimeFormat constructor")
  }
  if !intl.contains("new Intl.NumberFormat") {
    fail("expected Intl.NumberFormat constructor")
  }
  let sm = emit_package_sources(resolve_package(w, "StorageManager"))
  if !sm.contains("navigator.storage.getDirectory") {
    fail("expected navigator.storage.getDirectory")
  }
  let locks = emit_package_sources(resolve_package(w, "LockManager"))
  if !locks.contains("navigator.locks.request") {
    fail("expected navigator.locks.request")
  }
  let fs = emit_package_sources(resolve_package(w, "NodeFs"))
  if !fs.contains("mkdirSync") {
    fail("expected NodeFs.mkdir_sync")
  }
  let fsp = emit_package_sources(resolve_package(w, "NodeFsPromises"))
  if !fsp.contains("require(\"node:fs/promises\")") {
    fail("expected node:fs/promises")
  }
  let crypto = emit_package_sources(resolve_package(w, "NodeCrypto"))
  if !crypto.contains("require(\"node:crypto\")") {
    fail("expected node:crypto")
  }
  if !crypto.contains("randomBytes") {
    fail("expected NodeCrypto.random_bytes")
  }
  let timers = emit_package_sources(resolve_package(w, "NodeTimers"))
  if !timers.contains("require(\"node:timers/promises\")") {
    fail("expected node:timers/promises")
  }
  let util = emit_package_sources(resolve_package(w, "NodeUtil"))
  if !util.contains("require(\"node:util\")") {
    fail("expected node:util")
  }
  let err = emit_package_sources(resolve_package(w, "Error"))
  if !err.contains("pub type TypeError") {
    fail("expected TypeError")
  }
  if !err.contains("pub type AggregateError") {
    fail("expected AggregateError")
  }
  let temporal = emit_package_sources(resolve_package(w, "Temporal"))
  if !temporal.contains("Temporal.Now") {
    fail("expected Temporal.Now")
  }
  let wt = emit_package_sources(resolve_package(w, "NodeWorkerThreads"))
  if !wt.contains("require(\"node:worker_threads\")") || !wt.contains("__m.Worker") {
    fail("expected node:worker_threads Worker")
  }
  if !wt.contains("isMainThread") {
    fail("expected isMainThread")
  }
  let https = emit_package_sources(resolve_package(w, "NodeHttps"))
  if !https.contains(".request(") {
    fail("expected NodeHttps.request")
  }
  let net = emit_package_sources(resolve_package(w, "NodeNet"))
  if !net.contains("pub fn connect(") {
    fail("expected NodeNet.connect")
  }
  if !net.contains("pub type Socket") {
    fail("expected NodeNet.Socket")
  }
  let proc = emit_package_sources(resolve_package(w, "NodeProcess"))
  if !proc.contains("pub fn exit(") {
    fail("expected NodeProcess.exit")
  }
  let stream = emit_package_sources(resolve_package(w, "NodeStream"))
  if !stream.contains("pub fn Readable::pipe(") {
    fail("expected Readable.pipe")
  }
  if !stream.contains("pub fn Writable::write(") {
    fail("expected Writable.write")
  }
}

///|
test "constructors and sync methods raise JsError" {
  let ev = emit_package_sources(resolve_package(wb_build_ir_world(), "Event"))
  if !ev.contains(
    "pub fn EventTarget::dispatch_event(self : EventTarget, event : Event) -> Bool raise @JsRuntime.JsError",
  ) {
    fail("sync methods must raise JsError")
  }
  let arr = emit_package_sources(resolve_package(wb_build_ir_world(), "Array"))
  if !arr.contains("raise @JsRuntime.JsError") {
    fail("namespace functions must raise JsError")
  }
  let json = emit_package_sources(resolve_package(wb_build_ir_world(), "Json"))
  if !json.contains(
    "pub fn parse(text : String) -> @JsRuntime.Any raise @JsRuntime.JsError",
  ) {
    fail("JSON.parse must raise JsError")
  }
}

///|
test "Int32Array is a distinct typed array, not Bytes" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "ArrayBuffer"))
  if !src.contains("pub type Int32Array") {
    fail("expected Int32Array type")
  }
  if !src.contains("pub fn Int32Array::new(length : Int)") {
    fail("expected Int32Array(length)")
  }
  if !src.contains("new Int32Array(length)") {
    fail("expected JS new Int32Array(length)")
  }
  if !src.contains("pub fn Int32Array::from_buffer(") {
    fail("expected Int32Array::from_buffer")
  }
  if !src.contains("pub type Float64Array") {
    fail("expected Float64Array type")
  }
}

///|
test "AsyncDisposableStack is generated" {
  let src = emit_package_sources(resolve_package(wb_build_ir_world(), "Disposable"))
  if !src.contains("pub type AsyncDisposableStack") {
    fail("expected AsyncDisposableStack type")
  }
  if !src.contains("new AsyncDisposableStack()") {
    fail("expected JS new AsyncDisposableStack()")
  }
  if !src.contains("pub async fn AsyncDisposableStack::dispose_async(") {
    fail("expected disposeAsync → async dispose_async")
  }
}

///|
test "Event and Blob constructors survive optional unmapped args" {
  let w = wb_build_ir_world()
  let ev = emit_package_sources(resolve_package(w, "Event"))
  if !ev.contains("pub fn Event::new(type_ : String") {
    fail("expected Event(type, labelled EventInit fields)")
  }
  if !ev.contains("-> Event raise @JsRuntime.JsError") {
    fail("Event constructor must raise JsError")
  }
  if !ev.contains("raise @JsRuntime.JsError") {
    fail("Event methods/constructors must raise JsError")
  }
  if !ev.contains("bubbles? : Bool") {
    fail("expected EventInit bubbles? labelled optional")
  }
  if !ev.contains("pub(open) trait IsEvent") {
    fail("expected IsEvent trait")
  }
  if !ev.contains("pub fn CustomEvent::as_event(") {
    fail("expected CustomEvent::as_event")
  }
  let blob = emit_package_sources(resolve_package(w, "Blob"))
  if !blob.contains("pub fn Blob::new(") {
    fail("expected Blob constructor")
  }
}

///|
test "phase 4 generator unskips WinterTC holes" {
  let w = wb_build_ir_world()
  let worker = emit_package_sources(resolve_package(w, "Worker"))
  if !worker.contains("pub fn Worker::new(script_url : String") {
    fail("expected Worker constructor")
  }
  if !worker.contains("pub fn Worker::post_message(") {
    fail("expected Worker.post_message")
  }
  if !worker.contains("pub fn Worker::set_onmessage(") && !worker.contains("onmessage") {
    fail("expected Worker onmessage handler")
  }
  let streams = emit_package_sources(resolve_package(w, "Streams"))
  if !streams.contains("pub fn ReadableStream::get_reader(") {
    fail("expected ReadableStream.get_reader")
  }
  if !streams.contains("pub async fn ReadableStreamDefaultReader::read(") {
    fail("expected DefaultReader.read")
  }
  if !streams.contains("pub fn ReadableStream::pipe_through(") {
    fail("expected pipe_through")
  }
  if !streams.contains("_i2") {
    fail("expected pipe_through to pass transform and options as two JS dicts")
  }
  let crypto = emit_package_sources(resolve_package(w, "Crypto"))
  if !crypto.contains("pub async fn SubtleCrypto::generate_key(") {
    fail("expected generate_key")
  }
  if !crypto.contains("pub async fn SubtleCrypto::import_key(") {
    fail("expected import_key")
  }
  if !crypto.contains("pub async fn SubtleCrypto::export_key(") {
    fail("expected export_key")
  }
  let fetch = emit_package_sources(resolve_package(w, "Fetch"))
  if !fetch.contains("pub fn FormData::get(") {
    fail("expected FormData.get")
  }
  if !fetch.contains("pub fn Request::mode(") {
    fail("expected Request.mode enum as String")
  }
  let enc = emit_package_sources(resolve_package(w, "Encoding"))
  if !enc.contains("pub fn TextEncoder::encode_into(") {
    fail("expected encode_into")
  }
  let wasm = emit_package_sources(resolve_package(w, "WebAssembly"))
  if !wasm.contains("pub fn Module::exports(") {
    fail("expected Module.exports")
  }
  if !wasm.contains("JSTag") && !wasm.contains("js_tag") {
    fail("expected WebAssembly.JSTag")
  }
  let dtf = emit_package_sources(resolve_package(w, "Intl"))
  if !dtf.contains("new Intl.Collator") {
    fail("expected Intl.Collator")
  }
  if !dtf.contains("new Intl.PluralRules") {
    fail("expected Intl.PluralRules")
  }
  if !dtf.contains("new Intl.RelativeTimeFormat") {
    fail("expected Intl.RelativeTimeFormat")
  }
  let enc_omit = emit_package_sources(resolve_package(w, "Encoding"))
  if !enc_omit.contains("== null ?") && !enc_omit.contains("__a.pop()") {
    fail("expected optional JS args to be omitted when null")
  }
  let locks = emit_package_sources(resolve_package(w, "LockManager"))
  if !locks.contains("pub type Lock") {
    fail("expected Lock type")
  }
  if !locks.contains("pub async fn request_with_options(") {
    fail("expected locks.request(name, options, callback) overload")
  }
}

///|
test "phase 5 generator constants optional-null and unskips" {
  let w = wb_build_ir_world()
  let ev = emit_package_sources(resolve_package(w, "Event"))
  if !ev.contains("pub fn Event::none()") {
    fail("expected Event.NONE constant")
  }
  if !ev.contains("pub fn Event::capturing_phase()") {
    fail("expected Event.CAPTURING_PHASE constant")
  }
  if ev.contains("// skip Event.NONE") {
    fail("Event.NONE must not stay skipped")
  }
  if !ev.contains("source_element") {
    fail("expected [rename] srcElement = source_element")
  }
  if !ev.contains("from_option(capture)") && !ev.contains("from_option(once)") {
    fail("addEventListener options must go through from_option")
  }
  if ev.contains("callback : @JsRuntime.Any) -> Unit raise") &&
    !ev.contains("capture? : Bool") {
    fail("AddEventListenerOptions/boolean union should flatten")
  }
  if !ev.contains("pub fn PromiseRejectionEvent::new(") {
    fail("expected PromiseRejectionEvent constructor")
  }
  if !ev.contains("promise~ :") {
    fail("required dict field promise should be a labelled argument")
  }
  if ev.contains("// skip PromiseRejectionEvent.PromiseRejectionEvent") {
    fail("PromiseRejectionEvent constructor must not stay skipped")
  }
  if !ev.contains("pub fn MessageEvent::source(") {
    fail("expected MessageEvent.source")
  }
  let streams = emit_package_sources(resolve_package(w, "Streams"))
  if !streams.contains("pub fn ReadableStream::from(") &&
    !streams.contains("pub fn from(") {
    fail("expected ReadableStream.from")
  }
  if !streams.contains("pub fn CountQueuingStrategy::new(") {
    fail("expected CountQueuingStrategy constructor")
  }
  if !streams.contains("pub fn ByteLengthQueuingStrategy::new(") {
    fail("expected ByteLengthQueuingStrategy constructor")
  }
  if streams.contains(
    "highWaterMark? : Double, size? : @JsRuntime.Any, highWaterMark? : Double",
  ) {
    fail("TransformStream must uniquify duplicate QueuingStrategy labels")
  }
  if !streams.contains("readable_high_water_mark") {
    fail("expected readable_high_water_mark for the second QueuingStrategy")
  }
  if !streams.contains("__a.pop()") {
    fail("ReadableStream/TransformStream must omit trailing null ctor args")
  }
  let fetch = emit_package_sources(resolve_package(w, "Fetch"))
  if !fetch.contains("pub fn Request::duplex(") {
    fail("expected Request.duplex")
  }
  let es = emit_package_sources(resolve_package(w, "EventSource"))
  if !es.contains("pub fn EventSource::connecting()") {
    fail("expected EventSource.CONNECTING")
  }
  let dom = emit_package_sources(resolve_package(w, "DomException"))
  if !dom.contains("pub fn DOMException::index_size_err()") {
    fail("expected DOMException.INDEX_SIZE_ERR")
  }
  let arr = emit_package_sources(resolve_package(w, "Array"))
  if !arr.contains("pub fn find(") {
    fail("expected Array.find")
  }
  let obj = emit_package_sources(resolve_package(w, "Object"))
  if !obj.contains("pub fn Object::entries(") {
    fail("expected Object.entries")
  }
  let shared = emit_package_sources(resolve_package(w, "SharedWorker"))
  if !shared.contains("pub type SharedWorker") {
    fail("expected SharedWorker type")
  }
  let perm = emit_package_sources(resolve_package(w, "Permissions"))
  if !perm.contains("_i.name = name") {
    fail("Permissions.query must pass a PermissionDescriptor dict")
  }
  if perm.contains("navigator.permissions.query(name)") {
    fail("Permissions.query must not pass the name string as the descriptor")
  }
}

///|
test "phase 6 promise attributes wait and array holes" {
  let w = wb_build_ir_world()
  let sw = emit_package_sources(resolve_package(w, "ServiceWorker"))
  if !sw.contains("pub async fn ready()") {
    fail("ServiceWorker.ready must be async + wait")
  }
  if sw.contains("pub fn ready() -> @JsRuntime.Promise") {
    fail("ServiceWorker.ready must not stay a raw Promise getter")
  }
  if !sw.contains(".wait()") {
    fail("ServiceWorker.ready must wait the host promise")
  }
  let arr = emit_package_sources(resolve_package(w, "Array"))
  if !arr.contains("pub fn to_sorted(") {
    fail("expected Array.toSorted")
  }
  if !arr.contains("pub fn to_reversed(") {
    fail("expected Array.toReversed")
  }
  if !arr.contains("pub fn with_(") {
    fail("expected Array.with")
  }
  let obj = emit_package_sources(resolve_package(w, "Object"))
  if !obj.contains("pub fn Object::is_frozen(") {
    fail("expected Object.isFrozen")
  }
  let http = emit_package_sources(resolve_package(w, "NodeHttp"))
  if !http.contains("pub fn Server::address(") {
    fail("expected Server.address for listen(0) loopback")
  }
}

///|
test "phase 12 node leftovers urlpattern and cheap ecma" {
  let w = wb_build_ir_world()
  let cluster = emit_package_sources(resolve_package(w, "NodeCluster"))
  if !cluster.contains("require(\"node:cluster\")") {
    fail("expected node:cluster require")
  }
  if !cluster.contains("pub fn is_primary(") {
    fail("expected cluster.isPrimary")
  }
  if cluster.contains("listen(") {
    fail("cluster must not listen")
  }
  let vm = emit_package_sources(resolve_package(w, "NodeVm"))
  if !vm.contains("pub fn run_in_new_context(") {
    fail("expected vm.runInNewContext")
  }
  if !vm.contains("require(\"node:vm\")") {
    fail("expected node:vm require")
  }
  let http2 = emit_package_sources(resolve_package(w, "NodeHttp2"))
  if !http2.contains("pub fn create_server(") {
    fail("expected http2.createServer")
  }
  if !http2.contains("pub fn Http2Server::close(") {
    fail("expected Http2Server.close")
  }
  if !http2.contains("pub fn Http2Server::listen(") {
    fail("expected Http2Server.listen for loopback connect")
  }
  let dgram = emit_package_sources(resolve_package(w, "NodeDgram"))
  if !dgram.contains("pub fn create_socket(") {
    fail("expected dgram.createSocket")
  }
  if !dgram.contains("pub fn DgramSocket::close(") {
    fail("expected DgramSocket.close")
  }
  if !dgram.contains("pub fn DgramSocket::bind(") {
    fail("expected DgramSocket.bind")
  }
  let tty = emit_package_sources(resolve_package(w, "NodeTty"))
  if !tty.contains("pub fn isatty(") {
    fail("expected tty.isatty")
  }
  let url = emit_package_sources(resolve_package(w, "Url"))
  if !url.contains("pub fn URLPattern::from_init(") {
    fail("expected URLPattern.from_init for the no-baseURL overload")
  }
  if url.contains("skipped URLPattern overload") {
    fail("URLPattern Init ctor must not stay skipped")
  }
  let arr = emit_package_sources(resolve_package(w, "Array"))
  if !arr.contains("pub fn to_spliced(") {
    fail("expected Array.toSpliced")
  }
  let obj = emit_package_sources(resolve_package(w, "Object"))
  if !obj.contains("pub fn Object::is_sealed(") {
    fail("expected Object.isSealed")
  }
  let sm = emit_package_sources(resolve_package(w, "StorageManager"))
  if !sm.contains("pub fn FileSystemSyncAccessHandle::read(") {
    fail("expected FileSystemSyncAccessHandle.read")
  }
  if !sm.contains("pub fn FileSystemSyncAccessHandle::write(") {
    fail("expected FileSystemSyncAccessHandle.write")
  }
}

///|
test "phase 13 complete surfaces" {
  let w = wb_build_ir_world()
  let cluster = emit_package_sources(resolve_package(w, "NodeCluster"))
  if !cluster.contains("pub fn setup_primary(") {
    fail("expected cluster.setupPrimary")
  }
  if !cluster.contains("pub type ClusterWorker") {
    fail("expected ClusterWorker type")
  }
  let vm = emit_package_sources(resolve_package(w, "NodeVm"))
  if !vm.contains("pub fn compile_function(") {
    fail("expected vm.compileFunction")
  }
  if !vm.contains("pub fn Script::new(") {
    fail("expected vm.Script")
  }
  let http2 = emit_package_sources(resolve_package(w, "NodeHttp2"))
  if !http2.contains("pub fn create_secure_server(") {
    fail("expected http2.createSecureServer")
  }
  if !http2.contains("pub fn constants(") {
    fail("expected http2.constants")
  }
  let tty = emit_package_sources(resolve_package(w, "NodeTty"))
  if !tty.contains("pub fn WriteStream::has_colors(") {
    fail("expected tty.WriteStream.hasColors")
  }
  let fs = emit_package_sources(resolve_package(w, "NodeFs"))
  if !fs.contains("pub fn open_sync(") {
    fail("expected fs.openSync")
  }
  if !fs.contains("pub fn FSWatcher::close(") {
    fail("expected FSWatcher.close")
  }
  let idb = emit_package_sources(resolve_package(w, "IndexedDB"))
  if !idb.contains("pub fn IDBObjectStore::open_cursor(") {
    fail("expected IDBObjectStore.openCursor")
  }
  if !idb.contains("pub fn IDBRequest::set_onsuccess(") {
    fail("expected IDBRequest.onsuccess setter")
  }
  let sw = emit_package_sources(resolve_package(w, "ServiceWorker"))
  if !sw.contains("pub async fn get_registrations(") {
    fail("expected getRegistrations")
  }
  let cache = emit_package_sources(resolve_package(w, "CacheStorage"))
  if !cache.contains("pub async fn Cache::match_all(") {
    fail("expected Cache.matchAll")
  }
}

///|
test "phase 14 remaining production surfaces" {
  let w = wb_build_ir_world()
  let http2 = emit_package_sources(resolve_package(w, "NodeHttp2"))
  if !http2.contains("pub type Http2Stream") {
    fail("expected Http2Stream type")
  }
  if !http2.contains("pub fn Http2Session::request(") {
    fail("expected Http2Session.request")
  }
  let rl = emit_package_sources(resolve_package(w, "NodeReadline"))
  if !rl.contains("pub fn ReadlineInterface::close(") {
    fail("expected readline Interface.close")
  }
  let timers = emit_package_sources(resolve_package(w, "NodeTimers"))
  if !timers.contains("pub async fn set_immediate(") {
    fail("expected timers.setImmediate")
  }
  let ev = emit_package_sources(resolve_package(w, "NodeEvents"))
  if !ev.contains("pub async fn once(") {
    fail("expected events.once")
  }
  let date = emit_package_sources(resolve_package(w, "Date"))
  if !date.contains("pub fn Date::parse(") {
    fail("expected Date.parse")
  }
  let http = emit_package_sources(resolve_package(w, "NodeHttp"))
  if !http.contains("pub fn get(") {
    fail("expected http.get")
  }
  let fsp = emit_package_sources(resolve_package(w, "NodeFsPromises"))
  if !fsp.contains("pub async fn mkdtemp(") {
    fail("expected fs.promises.mkdtemp")
  }
  if fsp.contains("pub async fn watch(") {
    fail("fs.promises.watch must stay unmapped (async iterator hang)")
  }
  let obj = emit_package_sources(resolve_package(w, "Object"))
  if !obj.contains("pub fn Object::is_(") {
    fail("expected Object.is")
  }
}
///|
test "S4 docs: summary and Docs line on every pub item" {
  let w = wb_build_ir_world()
  let src = emit_package_sources(resolve_package(w, "Fetch"))
  if !src.contains(
      "/// Calls `Headers.prototype.append()`.\n/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Headers/append\npub fn Headers::append(",
    ) {
    fail("expected MDN member doc on Headers::append")
  }
  if !src.contains("/Web/API/Response/json_static\npub fn Response::from_json(") {
    fail("static members link the MDN _static page")
  }
  let lines = src.split("\n").to_array()
  for i, l in lines {
    if l.has_prefix("pub ") {
      let prev = if lines[i - 1] == "#external" { lines[i - 2] } else { lines[i - 1] }
      if !prev.has_prefix("/// ") {
        fail("undocumented: \{l}")
      }
    }
  }
  let fs = emit_package_sources(resolve_package(w, "NodeFs"))
  if !fs.contains("/// Docs: https://nodejs.org/api/fs.html\n") {
    fail("Node packages link nodejs.org/api/<module>.html")
  }
}

///|
test "S7 feature guards on non-baseline packages only" {
  let w = wb_build_ir_world()
  let idb = emit_package_sources(resolve_package(w, "IndexedDB"))
  if !idb.contains("pub fn is_available() -> Bool") ||
    !idb.contains("raise @JsRuntime.JsError {\n  require_available()\n") ||
    !idb.contains("/// \{SINCE_LINE}\n/// Docs:") {
    fail("IndexedDB must get is_available, guards and the Since line")
  }
  let fetch = emit_package_sources(resolve_package(w, "Fetch"))
  if fetch.contains("is_available") || fetch.contains("require_available") {
    fail("WinterTC baseline packages are not guarded")
  }
  let (out, n) = apply_feature_guards(
    "///|\n/// Docs: x\npub fn f() -> Int {\n  1\n}\npub fn T::m(self : T) -> Int {\n  1\n}\npub fn[S : @JsRuntime.JsValue] T::cast(value : S) -> T? {\n  None\n}",
  )
  assert_eq(n, 1)
  assert_true(out.contains("pub fn f() -> Int raise @JsRuntime.JsError {\n  require_available()"))
  assert_true(out.contains("/// \{SINCE_LINE}\n/// Docs: x"))
}

///|
test "S10 cast and cross-package upcast; S6 iterables" {
  let w = wb_build_ir_world()
  let abort = emit_package_sources(resolve_package(w, "Abort"))
  if !abort.contains("pub fn AbortSignal::as_event_target(self : AbortSignal) -> @Event.EventTarget") {
    fail("expected cross-package upcast")
  }
  if !abort.contains("pub fn[S : @JsRuntime.JsValue] AbortSignal::cast(value : S) -> AbortSignal?") {
    fail("expected AbortSignal::cast")
  }
  if !abort.contains("pub impl @JsRuntime.JsValue for AbortSignal with as_any") {
    fail("expected JsValue impl for AbortSignal")
  }
  if !abort.contains("pub fn AbortSignal::add_event_listener(") {
    fail("expected promoted EventTarget::add_event_listener on AbortSignal")
  }
  if !collect_cross_imports(resolve_package(w, "Abort")).contains("Event") {
    fail("upcast target package must be imported")
  }
  let msg = emit_package_sources(resolve_package(w, "Message"))
  if msg.contains("as_event_target") {
    fail("Event imports Message: the upcast would be an import cycle")
  }
  let fetch = emit_package_sources(resolve_package(w, "Fetch"))
  if !fetch.contains("pub fn Headers::iter2(self : Headers) -> Iter2[String, String]") {
    fail("expected Headers::iter2")
  }
}

///|
test "to_snake_case collapses acronym runs" {
  assert_eq(to_snake_case("ignoreBOM"), "ignore_bom")
  assert_eq(to_snake_case("baseURL"), "base_url")
  assert_eq(to_snake_case("toISOString"), "to_iso_string")
  assert_eq(to_snake_case("createObjectURL"), "create_object_url")
  assert_eq(to_snake_case("Float32Array"), "float32_array")
  assert_eq(to_snake_case("isIPv4"), "is_ipv4")
  assert_eq(to_snake_case("highWaterMark"), "high_water_mark")
}

///|
test "WEB-01: no extern js returns T? directly" {
  let w = wb_build_ir_world()
  let pkgs = [
    "Fetch", "Url", "Streams", "Event", "Symbol", "Intl", "Storage", "NodeHttp",
    "NodeChildProcess", "NodeReadline", "WebAssembly",
  ]
  for p in pkgs {
    let src = emit_package_sources(resolve_package(w, p))
    for raw in src.split("\n") {
      let line = raw.trim()
      if line.has_prefix("extern \"js\" fn ") && line.contains("?") {
        fail("nullable extern js return in \{p}: \{line}")
      }
    }
    if src.contains("@JsRuntime.Promise[") && src.contains("?]") {
      fail("nullable Promise return across FFI in \{p}")
    }
  }
}

///|
test "WEB-03: skip comments, parsed dictionaries/enums, and union widening" {
  let w = wb_build_ir_world()
  let streams = emit_package_sources(resolve_package(w, "Streams"))
  assert_true(streams.contains("// skip ReadableStream.async_iterable:"))
  let url = emit_package_sources(resolve_package(w, "Url"))
  assert_true(url.contains("// skip URLSearchParams.stringifier:"))
  let shared = emit_package_sources(resolve_package(w, "SharedWorker"))
  assert_true(shared.contains("options? : @JsRuntime.Any"))
  assert_true(shared.contains("pub fn SharedWorker::new(script_url : String"))
  assert_true(shared.contains("pub fn SharedWorker::from_script_url(script_url : @JsRuntime.Any"))
  let blob = emit_package_sources(resolve_package(w, "Blob"))
  assert_true(blob.contains("type_? : String"))
  assert_true(blob.contains("endings? : String"))
  assert_true(blob.contains("last_modified? : Int"))
  let fetch = emit_package_sources(resolve_package(w, "Fetch"))
  assert_true(fetch.contains("status? : Int, status_text? : String"))
  let enc = emit_package_sources(resolve_package(w, "Encoding"))
  assert_true(enc.contains("fatal? : Bool, ignore_bom? : Bool"))
  assert_true(enc.contains("stream? : Bool"))
  assert_true(enc.contains("destination : FixedArray[Byte]"))
  let ev = emit_package_sources(resolve_package(w, "Event"))
  assert_true(ev.contains("lineno? : Int, colno? : Int"))
  assert_true(ev.contains("last_event_id? : String"))
}

///|
test "WEB-03: node module cache emits single require and new surfaces" {
  let w = wb_build_ir_world()
  let fs = emit_package_sources(resolve_package(w, "NodeFs"))
  assert_eq(fs.split("require(\"node:fs\")").to_array().length(), 2)
  assert_true(fs.contains("pub type Stats"))
  assert_true(fs.contains("pub type Dirent"))
  assert_true(fs.contains("recursive? : Bool"))
  assert_true(fs.contains("force? : Bool"))
  let ws = emit_package_sources(resolve_package(w, "WebSocket"))
  assert_true(ws.contains("pub fn WebSocket::as_event_target("))
  assert_true(ws.contains("protocols? : Array[String]"))
  let idb = emit_package_sources(resolve_package(w, "IndexedDB"))
  assert_true(idb.contains("pub fn IDBDatabase::transaction_many("))
  assert_true(idb.contains("version? : Int"))
  let sm = emit_package_sources(resolve_package(w, "StorageManager"))
  assert_true(sm.contains("-> @Blob.File"))
  assert_true(sm.contains("create? : Bool"))
  assert_true(sm.contains("at? : Double"))
  let f = emit_package_sources(resolve_package(w, "Fetch"))
  assert_true(f.contains("pub async fn fetch_request("))
  assert_true(f.contains("integrity? : String"))
  let err = emit_package_sources(resolve_package(w, "Error"))
  if !err.contains("cause? : @JsRuntime.Any") {
    fail("expected Error cause?")
  }
  if !err.contains("pub fn ErrorObject::stack(") {
    fail("expected ErrorObject::stack")
  }
}

///|
test "browser DOM emits Is<Type>, as_<anc>, T::cast, nullable identity_option, and feature guards" {
  let w = wb_world_from_file("JsTools/testdata/dom_sample.json")
  let pkg = resolve_package(w, "Dom")
  let src = emit_package_sources(pkg)
  assert_true(src.contains("pub(open) trait IsNode"))
  assert_true(src.contains("pub fn Element::as_node("))
  assert_true(src.contains("pub fn[S : @JsRuntime.JsValue] Element::cast("))
  assert_true(src.contains("pub fn Element::node_name("))
  assert_true(src.contains("@JsRuntime.identity_option("))
  assert_true(src.contains("pub fn is_available() -> Bool"))
}

///|
test "browser DOM mutable byte buffers use FixedArray[Byte]" {
  let w = wb_build_ir_world()
  let canvas_src = emit_package_sources(resolve_package(w, "Canvas"))
  assert_true(canvas_src.contains("pub fn ImageData::data(self : ImageData) -> FixedArray[Byte]"))
  let gl_src = emit_package_sources(resolve_package(w, "WebGL"))
  assert_true(gl_src.contains("pixels : FixedArray[Byte]"))
  let gpu_src = emit_package_sources(resolve_package(w, "WebGPU"))
  assert_true(gpu_src.contains("pub fn GPUBuffer::get_mapped_range("))
  assert_true(gpu_src.contains("-> FixedArray[Byte]"))
  let audio_src = emit_package_sources(resolve_package(w, "WebAudio"))
  assert_true(audio_src.contains("pub fn AnalyserNode::get_byte_frequency_data(self : AnalyserNode, array : FixedArray[Byte])"))
}

///|
test "browser DOM indexables emit #alias(\"_[_]\") and iterables emit iter" {
  let w = wb_build_ir_world()
  let dom_src = emit_package_sources(resolve_package(w, "Dom"))
  assert_true(dom_src.contains("#alias(\"_[_]\")"))
  assert_true(dom_src.contains("pub fn NodeList::iter(self : NodeList) -> Iter[Node]"))
  assert_true(dom_src.contains("pub fn DOMTokenList::iter(self : DOMTokenList) -> Iter[String]"))
  assert_true(dom_src.contains("pub fn Node::as_event_target(self : Node) -> @Event.EventTarget"))
}
