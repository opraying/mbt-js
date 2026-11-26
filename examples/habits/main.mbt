///|
/// The cross-platform habit snippets (API_CONSISTENCY.md §3, README
/// "Habits") for the JS host, kept compiling by the whole-module check.
/// `moon run examples/habits --target js -- --run` also executes them
/// offline.

///|
/// §3.1 Show text (browser DOM UI when `@Window.is_available()`).
fn hello() -> Unit {
  println("Hello from MoonBit")
}

///|
fn render_ui() -> Unit raise @JsRuntime.JsError {
  if !@Window.is_available() {
    return
  }
  let doc = @Window.document()
  match doc.query_selector("#app") {
    Some(root) => {
      let btn = doc.create_element("button")
      btn.set_text_content("Click me")
      ignore(root.append_node(btn))
      let _sub = btn.on("click", fn(e) {
        match @UiEvent.MouseEvent::cast(e) {
          Some(me) => println("clicked at \{me.client_x()},\{me.client_y()}")
          None => ()
        }
      })
      match @Html.HTMLButtonElement::cast(btn) {
        Some(b) => {
          b.set_disabled(false)
          let _bsub = b.on_click(fn(me) {
            println("button clicked at \{me.client_x()},\{me.client_y()}")
          })
        }
        None => ()
      }
    }
    None => ()
  }
}

///|
fn draw_canvas(
  canvas : @Canvas.HTMLCanvasElement,
) -> Unit raise @JsRuntime.JsError {
  match canvas.get_context_2d() {
    Some(ctx) => {
      ctx.set_fill_color("#3366ff")
      ctx.begin_path()
      ctx.move_to(10.0, 10.0)
      ctx.line_to(110.0, 10.0)
      ctx.line_to(60.0, 90.0)
      ctx.close_path()
      ctx.fill()
    }
    None => ()
  }
}

///|
fn check_html_doc(doc : @Html.HTMLDocument) -> String {
  doc.title()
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
fn click_twice(count : Ref[Int32]) -> Unit raise @JsRuntime.JsError {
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
  ignore(draw_canvas)
  ignore(check_html_doc)
  if @env.args().contains("--run") {
    render_ui() catch {
      e => abort(describe(e))
    }
    let _raf = @JsRuntime.has_animation_frame()
    let count : Ref[Int32] = { val: 0, }
    click_twice(count) catch {
      e => abort(describe(e))
    }
    println("clicks=\{count.val}")
    let body = fetch_or_timeout("data:,habits") catch {
      e => abort(describe(e))
    }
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
