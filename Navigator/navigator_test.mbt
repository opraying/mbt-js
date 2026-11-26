///|
async test "navigator skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("navigator")) {
    ()
  } else {
    assert_true(@Navigator.user_agent().length() > 0)
    ignore(@Navigator.hardware_concurrency())
    let raw_nav = @JsRuntime.global_this().get("navigator")
    if !@JsRuntime.is_nullish(raw_nav.get("language")) {
      ignore(@Navigator.language())
    }
    if !@JsRuntime.is_nullish(raw_nav.get("languages")) {
      ignore(@Navigator.languages())
    }
    if !@JsRuntime.is_nullish(raw_nav.get("onLine")) {
      ignore(@Navigator.on_line())
    }
    if !@JsRuntime.is_nullish(raw_nav.get("maxTouchPoints")) {
      ignore(@Navigator.max_touch_points())
    }
    let nav : @Navigator.Navigator = @JsRuntime.from_any(
      @JsRuntime.global_this().get("navigator"),
    )
    if !nav.can_share() {
      let threw = try {
        nav.share_text(text="hello")
        false
      } catch {
        e => {
          assert_true(e.is_unavailable())
          assert_eq(e.domain(), "NotSupportedError")
          true
        }
      }
      assert_true(threw)
    }
  }
}

///|
async test "Navigator::can_share and share_text guard and invoke share" {
  let unshared : @Navigator.Navigator = @JsRuntime.from_any(
    @JsRuntime.new_object(),
  )
  assert_false(unshared.can_share())
  let threw = try {
    unshared.share_text(title="T", text="B", url="https://example.com")
    false
  } catch {
    e => {
      assert_true(e.is_unavailable())
      assert_eq(e.domain(), "NotSupportedError")
      true
    }
  }
  assert_true(threw)

  let shared_payload : Ref[@JsRuntime.Any] = { val: @JsRuntime.undefined(), }
  let fake_nav : @Navigator.Navigator = @JsRuntime.from_any(
    @JsRuntime.from_entries([
      (
        "share",
        @JsRuntime.from_fn1(fn(data : @JsRuntime.Any) {
          shared_payload.val = data
          @JsRuntime.Promise::resolve(()).to_any()
        }),
      ),
    ]),
  )
  assert_true(fake_nav.can_share())
  fake_nav.share_text(
    title="Holt",
    text="Hello World",
    url="https://example.com/share",
  )
  assert_eq(shared_payload.val["title"].cast(), "Holt")
  assert_eq(shared_payload.val["text"].cast(), "Hello World")
  assert_eq(shared_payload.val["url"].cast(), "https://example.com/share")
}
