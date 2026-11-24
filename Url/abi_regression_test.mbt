///|
test "Url URLPatternResult typed pathname and group extraction" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("URLPattern")) {
    ()
  } else {
    let pat = @Url.URLPattern::new("https://example.com/users/:id")
    let hit = pat.exec(
      input=@Url.URLPatternInput::Pattern("https://example.com/users/42"),
    )
    match hit {
      Some(res) => {
        assert_eq(res.pathname().input(), "/users/42")
        assert_eq(res.pathname().get_group("id"), Some("42"))
      }
      None => assert_true(false)
    }
    let miss = pat.exec(
      input=@Url.URLPatternInput::Pattern("https://example.com/other/42"),
    )
    assert_true(miss is None)

    // 2-arg options overload (base_url omitted, ignore_case=true)
    let pat_ic = @Url.URLPattern::new(
      "https://example.com/Items/:id",
      ignore_case=true,
    )
    assert_true(
      pat_ic.test_(
        input=@Url.URLPatternInput::Pattern("https://example.com/items/99"),
      ),
    )

    // 2-arg base_url overload (ignore_case omitted)
    let pat_rel = @Url.URLPattern::new(
      "/posts/:slug",
      base_url="https://example.com",
    )
    assert_eq(
      pat_rel
      .exec(input=@Url.URLPatternInput::Pattern("https://example.com/posts/hi"))
      .unwrap()
      .pathname()
      .get_group("slug"),
      Some("hi"),
    )
  }
}
