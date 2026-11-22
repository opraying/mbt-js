///|
test "DateTimeFormat and NumberFormat" {
  let dtf = @Intl.DateTimeFormat::new(locale="en")
  assert_true(dtf.format(0.0).length() > 0)
  assert_true(dtf.format_to_parts(value=0.0).length() > 0)
  let nf = @Intl.NumberFormat::new(locale="en")
  assert_true(nf.format(1.5).length() > 0)
  assert_true(nf.format_to_parts(value=1.5).length() > 0)
  let col = @Intl.Collator::new(locale="en")
  ignore(col.compare("a", "b"))
  ignore(col.resolved_options())
  let pr = @Intl.PluralRules::new(locale="en")
  assert_true(pr.select(1.0).length() > 0)
  let rtf = @Intl.RelativeTimeFormat::new(locale="en")
  assert_true(rtf.format(-1.0, "day").length() > 0)
}

///|
test "ListFormat DisplayNames Segmenter Locale" {
  let lf = @Intl.ListFormat::new(locale="en", type_="conjunction")
  assert_true(
    lf.format(@JsRuntime.json_parse("[\"a\",\"b\"]")).length() > 0,
  )
  ignore(lf.format_to_parts(@JsRuntime.json_parse("[\"a\",\"b\"]")))
  let dn = @Intl.DisplayNames::new(locale="en", type_="language")
  assert_true(dn.of("en") is Some(_))
  let dn_none = @Intl.DisplayNames::new(
    locale="en",
    type_="language",
    fallback="none",
  )
  assert_eq(dn_none.of("qaa"), None)
  let seg = @Intl.Segmenter::new(locale="en", granularity="word")
  ignore(seg.segment("hello world"))
  let loc = @Intl.Locale::new("en-US")
  assert_true(loc.base_name().length() > 0)
  assert_true(loc.language().length() > 0)
}

///|
test "DurationFormat skipped when missing" {
  let intl = @JsRuntime.global_this().get("Intl")
  if @JsRuntime.is_undefined(intl) ||
    @JsRuntime.is_undefined(intl.get("DurationFormat")) {
    ()
  } else {
    let df = @Intl.DurationFormat::new(locale="en")
    ignore(df.format(@JsRuntime.json_parse("{\"seconds\":1}")))
  }
}
