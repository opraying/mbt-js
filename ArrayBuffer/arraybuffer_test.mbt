///|
test "array buffer length and data view roundtrip" {
  let buf = @ArrayBuffer.ArrayBuffer::new(8)
  assert_eq(buf.byte_length(), 8)
  let view = @ArrayBuffer.DataView::new(buf)
  view.set_uint8(0, 42)
  assert_eq(view.get_uint8(0), 42)
  assert_eq(view.byte_length(), 8)
  let sliced = buf.slice(0)
  assert_eq(sliced.byte_length(), 8)
}

///|
test "shared array buffer length when present" {
  let sab = try {
    Some(@ArrayBuffer.SharedArrayBuffer::new(4))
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
  let i8 = @ArrayBuffer.Int8Array::new(2)
  assert_eq(i8.length(), 2)
  assert_eq(i8.byte_length(), 2)
  let f64 = @ArrayBuffer.Float64Array::new(2)
  assert_eq(f64.length(), 2)
  assert_eq(f64.byte_length(), 16)
  let buf = @ArrayBuffer.ArrayBuffer::new(16)
  let ta = @ArrayBuffer.Int32Array::from_buffer(buf)
  assert_eq(ta.length(), 4)
  assert_eq(ta.byte_length(), 16)
}

///|
test "int32 array length is element count not bytes" {
  let ta = @ArrayBuffer.Int32Array::new(4)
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

///|
test "typed array indexing, from_array, and to_array across element types" {
  let f32 = @ArrayBuffer.Float32Array::from_array([1.5, -2.25, 3.0][:])
  assert_eq(f32.length(), 3)
  assert_eq(f32[0], 1.5)
  assert_eq(f32[1], -2.25)
  f32[2] = 4.5
  assert_eq(f32.to_array(), [1.5, -2.25, 4.5])

  let f64 = @ArrayBuffer.Float64Array::from_array([0.125, -9.5][:])
  f64[1] = 2.75
  assert_eq(f64.to_array(), [0.125, 2.75])

  let i8 = @ArrayBuffer.Int8Array::from_array([-128, 127][:])
  i8[0] = -5
  assert_eq(i8.to_array(), [-5, 127])

  let u8c = @ArrayBuffer.Uint8ClampedArray::from_array([-10, 128, 300][:])
  assert_eq(u8c.to_array(), [0, 128, 255])
  u8c[1] = 42
  assert_eq(u8c[1], 42)

  let i16 = @ArrayBuffer.Int16Array::from_array([-32768, 32767][:])
  i16[0] = 1024
  assert_eq(i16.to_array(), [1024, 32767])

  let u16 = @ArrayBuffer.Uint16Array::from_array([0, 65535][:])
  u16[0] = 512
  assert_eq(u16.to_array(), [512, 65535])

  let i32 = @ArrayBuffer.Int32Array::from_array([-100000, 100000][:])
  i32[1] = 42
  assert_eq(i32.to_array(), [-100000, 42])

  let u32 = @ArrayBuffer.Uint32Array::from_array([0U, 0x8000_0001U][:])
  assert_eq(u32[1], 0x8000_0001U)
  u32[0] = 0xFFFF_FFFFU
  assert_eq(u32.to_array(), [0xFFFF_FFFFU, 0x8000_0001U])

  let bi64 = @ArrayBuffer.BigInt64Array::from_array(
    [-9223372036854775808L, 42L][:],
  )
  assert_eq(bi64[0], -9223372036854775808L)
  bi64[1] = 9223372036854775807L
  assert_eq(bi64.to_array(), [-9223372036854775808L, 9223372036854775807L])

  let bu64 = @ArrayBuffer.BigUint64Array::from_array(
    [0UL, 0xFFFF_FFFF_FFFF_FFFFUL][:],
  )
  assert_eq(bu64[1], 0xFFFF_FFFF_FFFF_FFFFUL)
  bu64[0] = 1234567890123456789UL
  assert_eq(bu64.to_array(), [1234567890123456789UL, 0xFFFF_FFFF_FFFF_FFFFUL])
}
