///|
test "DateTimeFormat and NumberFormat" {
  let dtf = @Intl.DateTimeFormat::DateTimeFormat(locale="en")
  assert_true(dtf.format(0.0).length() > 0)
  assert_true(dtf.format_to_parts(value=0.0).length() > 0)
  let nf = @Intl.NumberFormat::NumberFormat(locale="en")
  assert_true(nf.format(1.5).length() > 0)
  assert_true(nf.format_to_parts(value=1.5).length() > 0)
  let col = @Intl.Collator::Collator(locale="en")
  ignore(col.compare("a", "b"))
  ignore(col.resolved_options())
  let pr = @Intl.PluralRules::PluralRules(locale="en")
  assert_true(pr.select(1.0).length() > 0)
  let rtf = @Intl.RelativeTimeFormat::RelativeTimeFormat(locale="en")
  assert_true(rtf.format(-1.0, "day").length() > 0)
}

///|
test "ListFormat DisplayNames Segmenter Locale" {
  let lf = @Intl.ListFormat::ListFormat(locale="en", type_="conjunction")
  assert_true(
    lf.format(@JsRuntime.json_parse("[\"a\",\"b\"]")).length() > 0,
  )
  ignore(lf.format_to_parts(@JsRuntime.json_parse("[\"a\",\"b\"]")))
  let dn = @Intl.DisplayNames::DisplayNames(locale="en", type_="language")
  ignore(dn.of("en"))
  let seg = @Intl.Segmenter::Segmenter(locale="en", granularity="word")
  ignore(seg.segment("hello world"))
  let loc = @Intl.Locale::Locale("en-US")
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
    let df = @Intl.DurationFormat::DurationFormat(locale="en")
    ignore(df.format(@JsRuntime.json_parse("{\"seconds\":1}")))
  }
}
