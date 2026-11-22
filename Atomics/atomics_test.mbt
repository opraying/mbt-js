///|
test "is_lock_free for 4-byte cells" {
  assert_eq(@Atomics.is_lock_free(4), true)
}

///|
test "store load add on int32 shared buffer" {
  let sab = try {
    Some(
      @JsRuntime.try_sync(fn() {
        let cls = @JsRuntime.global_this().get("SharedArrayBuffer")
        @JsRuntime.js_new(cls, FixedArray::from_array([@JsRuntime.any(4)][:]))
      }),
    )
  } catch {
    _ => None
  }
  match sab {
    None => ()
    Some(buf) => {
      let ta = @ArrayBuffer.Int32Array::from_buffer(buf)
      assert_eq(@Atomics.store(ta, 0, 7), 7)
      assert_eq(@Atomics.load(ta, 0), 7)
      assert_eq(@Atomics.add(ta, 0, 1), 7)
      assert_eq(@Atomics.load(ta, 0), 8)
    }
  }
}
