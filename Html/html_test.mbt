///|
test "Html is_available guard and HTMLDocument alias" {
  assert_false(@Html.is_available())
  let _doc : @Html.HTMLDocument? = None
  ignore(_doc)
}
