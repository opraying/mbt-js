///|
async test "cookieStore skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("cookieStore")) {
    ()
  } else {
    ignore(@CookieStore.get_all())
    ignore(@CookieStore.get("mbt-js"))
    ignore(@CookieStore.set("mbt-js", "1")) catch {
      _ => ()
    }
    ignore(@CookieStore.delete_("mbt-js")) catch {
      _ => ()
    }
  }
}
