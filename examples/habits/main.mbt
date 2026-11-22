///|
/// The cross-platform habit snippets (API_CONSISTENCY.md §3, README
/// "Habits") for the JS host, kept compiling by the whole-module check.
/// `moon run examples/habits --target js -- --run` also executes them
/// offline.

///|
/// §3.1 Show text. No window: DOM is out of scope for opraying/js.
fn hello() -> Unit {
  println("Hello from MoonBit")
}

///|
/// §3.2 HTTP GET (bytes).
async fn fetch(url : String) -> Bytes raise @JsRuntime.JsError {
  @Fetch.fetch(url).bytes()
}

///|
/// §3.3 Async with a timeout (the host fetch is aborted on timeout).
fn fetch_with_timeout(url : String) -> Unit {
  @JsRuntime.run_async(async fn() {
    match @JsRuntime.with_timeout_ms(5000, async fn() { fetch(url) }) {
      Some(bytes) => println("got \{bytes.length()} bytes")
      None => println("timed out")
    }
  })
}

///|
/// §3.3 raising form.
async fn fetch_or_timeout(url : String) -> Bytes raise @JsRuntime.JsError {
  @JsRuntime.with_timeout(5000, async fn() { fetch(url) })
}

///|
/// §3.4 Handle a "click": an `EventTarget` stands in for the button.
fn click_twice(count : Ref[Int]) -> Unit raise @JsRuntime.JsError {
  let target = @Event.EventTarget::new()
  let _sub = target.on("click", fn(_e) { count.val += 1 })
  ignore(target.dispatch_event(@Event.Event::new("click")))
  ignore(target.dispatch_event(@Event.Event::new("click")))
  _sub.cancel()
}

///|
/// §3.5 Read a file (Node only: `@NodeFsPromises.is_available()`).
async fn read_text(path : String) -> String raise @JsRuntime.JsError {
  @NodeFsPromises.read_file(path)
}

///|
/// §3.6 No host classes to subclass: pass a host-shaped object.
fn underlying_source() -> @JsRuntime.Any {
  @JsRuntime.from_entries([
    ("start", @JsRuntime.from_fn1(fn(_ctrl : @JsRuntime.Any) { () })),
  ])
}

///|
/// Error habit: classify, don't string-match.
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
async fn main {
  hello()
  if @env.args().contains("--run") {
    let count : Ref[Int] = { val: 0 }
    click_twice(count) catch { e => abort(describe(e)) }
    println("clicks=\{count.val}")
    let body = fetch_or_timeout("data:,habits") catch { e => abort(describe(e)) }
    println("fetched \{body.length()} bytes")
    if @NodeFsPromises.is_available() {
      let text = read_text("moon.mod") catch { e => abort(describe(e)) }
      println("read \{text.length()} chars")
    }
    fetch_with_timeout("data:,habits")
    @JsRuntime.sleep_ms(50)
  }
  ignore(underlying_source)
}
