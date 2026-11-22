///|
test "description and global registry" {
  let a = @Symbol.Symbol::Symbol(description="x")
  assert_eq(a.description(), Some("x"))
  let shared = @Symbol.Symbol::for_("k")
  assert_eq(@Symbol.Symbol::key_for(shared), Some("k"))
}
