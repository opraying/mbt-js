///|
test "test matches with ignore-case flag" {
  let re = @RegExp.RegExp::RegExp("a+", flags="i")
  assert_eq(re.test_("A"), true)
  assert_eq(re.test_("b"), false)
  assert_eq(re.source(), "a+")
  assert_eq(re.ignore_case(), true)
  assert_eq(re.global(), false)
}
