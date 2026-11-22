///|
test "description and global registry" {
  let a = @Symbol.Symbol::new(description="x")
  assert_eq(a.description(), Some("x"))
  let bare = @Symbol.Symbol::new()
  assert_eq(bare.description(), None)
  assert_eq(@Symbol.Symbol::key_for(a), None)
  let shared = @Symbol.Symbol::for_("k")
  assert_eq(@Symbol.Symbol::key_for(shared), Some("k"))
}
