///|
test "now is a positive unix timestamp" {
  let n = @Date.Date::now()
  inspect(n > 0.0, content="true")
}

///|
test "constructed date has an iso string with T" {
  let d = @Date.Date::new()
  inspect(d.to_iso_string().contains("T"), content="true")
  inspect(d.get_time() > 0.0, content="true")
  ignore(d.to_utc_string())
  ignore(@Date.Date::parse("1970-01-01T00:00:00.000Z"))
  ignore(d.get_full_year())
  ignore(d.get_month())
  ignore(d.get_date())
  ignore(d.to_json())
  ignore(d.to_string())
  ignore(d.get_hours())
  ignore(d.get_minutes())
  ignore(d.get_seconds())
}
