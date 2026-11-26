///|
test "join basename dirname" {
  let p = @NodePath.join("a", "b")
  assert_eq(@NodePath.basename(p), "b")
  assert_eq(@NodePath.dirname(p), "a")
}

///|
test "resolve relative parse sep" {
  let abs = @NodePath.resolve(".", "moon.mod")
  assert_true(abs.length() > 0)
  let rel = @NodePath.relative("a", "a/b")
  assert_true(rel.length() > 0)
  ignore(@NodePath.parse("a/b.txt"))
  assert_true(@NodePath.sep().length() > 0)
  assert_eq(@NodePath.extname("a/b.txt"), ".txt")
  assert_eq(@NodePath.is_absolute("/a"), true)
  ignore(@NodePath.normalize("a/./b"))
  ignore(
    @NodePath.format(@JsRuntime.json_parse("{\"dir\":\"a\",\"base\":\"b\"}")),
  )
  assert_true(@NodePath.delimiter().length() > 0)
}
