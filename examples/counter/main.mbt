///|
/// The cross-platform `counter` example (API_CONSISTENCY.md §3.4, D12) on the
/// JS host: no DOM, so the "button" is an `EventTarget` receiving `"click"`
/// events from a timer and the "label" is stdout.
///
///   moon run examples/counter --target js -- --smoke   # two clicks, prints count=2
///   moon run examples/counter --target js              # five clicks
async fn main {
  let smoke = @env.args().contains("--smoke")
  let clicks = if smoke { 2 } else { 5 }
  let button = @Event.EventTarget::new() catch { e => abort("\{e}") }
  let count : Ref[Int32] = { val: 0, }
  let sub = button.on("click", fn(_e) {
    count.val += 1
    println("Count: \{count.val}")
  })
  let ticker = @JsRuntime.on_timeout(20, fn() {
    let click = @Event.Event::new("click") catch { e => abort("\{e}") }
    ignore(button.dispatch_event(click)) catch {
      e => abort("\{e}")
    }
  })
  while count.val < clicks {
    @JsRuntime.sleep_ms(5)
  }
  ticker.cancel()
  sub.cancel()
  println("count=\{count.val}")
}
