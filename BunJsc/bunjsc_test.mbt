///|
test "BunJsc serialize, heap stats, and feature guard" {
  if !@BunJsc.is_available() {
    let unavailable = try {
      ignore(@BunJsc.heap_size())
      false
    } catch {
      e => e.is_unavailable()
    }
    assert_true(unavailable)
    return
  }
  assert_true(@BunJsc.heap_size() > 0.0)
  assert_true(
    @BunJsc.estimate_shallow_memory_usage_of(@JsRuntime.any("hello")) >= 0.0,
  )
  let obj = @JsRuntime.from_entries([("k", @JsRuntime.any(99))])
  let ab = @BunJsc.serialize(obj)
  let restored = @BunJsc.deserialize(ab)
  assert_eq((restored.get("k").cast() : Int32), 99)
  ignore(@BunJsc.eden_gc())
  @BunJsc.drain_microtasks()
}
