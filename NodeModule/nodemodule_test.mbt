///|
test "NodeModule builtin inspection and stripTypeScriptTypes" {
  assert_true(@NodeModule.is_available())
  if @JsRuntime.is_bun() {
    return
  }
  assert_true(@NodeModule.is_builtin("node:fs"))
  assert_true(@NodeModule.is_builtin("node:sqlite"))
  assert_false(@NodeModule.is_builtin("not-a-node-builtin-xyz"))
  assert_true(@NodeModule.builtin_modules().contains("fs"))
  let js = @NodeModule.strip_typescript_types("const n: number = 7;")
  assert_true(js.contains("const n"))
  assert_false(js.contains(": number"))
  let payload = @JsRuntime.json_parse(
    "{\"version\":3,\"file\":\"out.js\",\"sources\":[\"a.ts\"],\"names\":[\"foo\"],\"mappings\":\"AAAA\"}",
  )
  let sm = @NodeModule.SourceMap::new(payload)
  assert_true(@NodeModule.SourceMap::cast(sm.as_any()) is Some(_))
  let entry = sm.find_entry(0, 0).unwrap()
  assert_eq(entry.generated_line(), 0)
  assert_eq(entry.original_source(), Some("a.ts"))
  assert_eq(entry.name(), Some("foo"))
  let orig = sm.find_origin(1, 1).unwrap()
  assert_eq(orig.file_name(), "a.ts")
  assert_eq(orig.line_number(), 1)
  let empty_payload = @JsRuntime.json_parse(
    "{\"version\":3,\"sources\":[\"a.ts\"],\"mappings\":\"\"}",
  )
  let empty_sm = @NodeModule.SourceMap::new(empty_payload)
  assert_true(empty_sm.find_entry(0, 0) is None)
  assert_true(empty_sm.find_origin(1, 1) is None)
}
