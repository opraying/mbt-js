///|
test "NodeV8 heap statistics and serialize/deserialize" {
  assert_true(@NodeV8.is_available())
  let stats = @NodeV8.get_heap_statistics()
  assert_true(stats.total_heap_size() >= 0.0)
  assert_true(stats.used_heap_size() >= 0.0)
  assert_true(stats.heap_size_limit() >= 0.0)
  assert_true(stats.malloced_memory() >= 0.0)
  assert_true(stats.external_memory() >= 0.0)
  if !@JsRuntime.is_bun() {
    assert_true(@NodeV8.cached_data_version_tag() != 0)
    assert_true(@NodeV8.get_heap_space_statistics().length() > 0)
    ignore(@NodeV8.get_heap_code_statistics())
    let obj = @JsRuntime.from_entries([("msg", @JsRuntime.any("v8-roundtrip"))])
    let bytes = @NodeV8.serialize(obj)
    let out = @NodeV8.deserialize(bytes)
    assert_eq((out.get("msg").cast() : String), "v8-roundtrip")
  } else {
    // Bun 1.4+ implements cachedDataVersionTag; older Bun throws NotImplementedError.
    ignore(@NodeV8.cached_data_version_tag()) catch {
      _ => ()
    }
  }
}
