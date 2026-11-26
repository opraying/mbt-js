///|
async test "caches skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("caches")) {
    ()
  } else {
    ignore(@CacheStorage.has("mbt-js"))
    let cache = @CacheStorage.open("mbt-js")
    ignore(cache.match_(@JsRuntime.any("/")))
    ignore(cache.keys())
    ignore(cache.match_all())
    ignore(cache.delete_(@JsRuntime.any("/")))
    ignore(cache.add(@JsRuntime.any("data:text/plain,mbt-js"))) catch {
      _ => ()
    }
    ignore(cache.add_all(@JsRuntime.json_parse("[]"))) catch {
      _ => ()
    }
    ignore(cache.put(@JsRuntime.any("/"), @JsRuntime.any("x"))) catch {
      _ => ()
    }
  }
}
