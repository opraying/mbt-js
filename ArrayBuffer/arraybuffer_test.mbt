///|
test "array buffer length and data view roundtrip" {
  let buf = @ArrayBuffer.ArrayBuffer::ArrayBuffer(8)
  assert_eq(buf.byte_length(), 8)
  let view = @ArrayBuffer.DataView::DataView(buf)
  view.set_uint8(0, 42)
  assert_eq(view.get_uint8(0), 42)
  assert_eq(view.byte_length(), 8)
  let sliced = buf.slice(0)
  assert_eq(sliced.byte_length(), 8)
}

///|
test "shared array buffer length when present" {
  let sab = try {
    Some(@ArrayBuffer.SharedArrayBuffer::SharedArrayBuffer(4))
  } catch {
    _ => None
  }
  match sab {
    None => ()
    Some(buf) => assert_eq(buf.byte_length(), 4)
  }
}

///|
test "typed arrays cover remaining element types and from_buffer" {
  let i8 = @ArrayBuffer.Int8Array::Int8Array(2)
  assert_eq(i8.length(), 2)
  assert_eq(i8.byte_length(), 2)
  let f64 = @ArrayBuffer.Float64Array::Float64Array(2)
  assert_eq(f64.length(), 2)
  assert_eq(f64.byte_length(), 16)
  let buf = @ArrayBuffer.ArrayBuffer::ArrayBuffer(16)
  let ta = @ArrayBuffer.Int32Array::from_buffer(buf.as_any())
  assert_eq(ta.length(), 4)
  assert_eq(ta.byte_length(), 16)
}

///|
test "int32 array length is element count not bytes" {
  let ta = @ArrayBuffer.Int32Array::Int32Array(4)
  assert_eq(ta.length(), 4)
  assert_eq(ta.byte_length(), 16)
  assert_eq(
    @JsRuntime.js_instanceof(
      ta.as_any(),
      @JsRuntime.global_this().get("Uint8Array"),
    ),
    false,
  )
  assert_eq(
    @JsRuntime.js_instanceof(
      ta.as_any(),
      @JsRuntime.global_this().get("Int32Array"),
    ),
    true,
  )
}
