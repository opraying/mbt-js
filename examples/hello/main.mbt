///|
/// JsRuntime smoke example. Runs on any ECMA-429 host (Node 18+, Deno, Bun,
/// browsers) after `moon run examples/hello --target js`.
/// Uses `async fn main` so `Promise.wait` / `fetch` share `moonbitlang/core/async`.
async fn main {
  let obj = @JsRuntime.from_entries([
    ("platform", @JsRuntime.any("js")),
    ("runtime", @JsRuntime.any("host")),
  ])
  let j = @JsRuntime.json_stringify(obj) catch { e => abort("json: \{e}") }
  println("json=\{j}")

  obj.set("n", @JsRuntime.any(1))
  let n : Int32 = obj.get("n").cast()
  println("n=\{n}")

  let missing : String? = @JsRuntime.identity_option(obj.get("nope"))
  match missing {
    None => println("missing=true")
    Some(value) => abort("missing \{value}")
  }

  let ok = @JsRuntime.try_sync(fn() { @JsRuntime.any("ok") }) catch {
    e => abort("try_sync: \{e}")
  }
  let s : String = ok.cast()
  println("try_sync=\{s}")

  let v : Int32 = @JsRuntime.Promise::resolve(7).wait() catch { _ => panic() }
  println("promise=\{v}")
  let body = @Fetch.fetch("data:text/plain,hello").text() catch {
    _ => abort("fetch")
  }
  match body {
    "hello" => println("fetch=\{body}")
    other => abort("fetch \{other}")
  }
  println("hello: ok")
}
