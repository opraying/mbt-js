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
  let sab = Some(@ArrayBuffer.SharedArrayBuffer::new(4)) catch { _ => None }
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

///|
test "typed array zero-copy clamped_view slicing and bounds clamping" {
  let u8c = @ArrayBuffer.Uint8ClampedArray::from_array([10, 20, 30, 40, 50][:])
  let mid = u8c[1:4]
  assert_eq(mid.to_array(), [20, 30, 40])
  assert_true(mid.buffer().as_any() == u8c.buffer().as_any())
  // Mutating the view mutates the underlying buffer (zero-copy)
  mid[1] = 99
  assert_eq(u8c[2], 99)

  // Clamped bounds: negative start, overflowing end, inverted range, empty slice
  assert_eq(u8c[-5:2].to_array(), [10, 20])
  assert_eq(u8c[3:100].to_array(), [40, 50])
  assert_eq(u8c[4:1].to_array(), [])
  assert_eq(u8c[-9:-3].to_array(), [])
  assert_eq(u8c[:].to_array(), [10, 20, 99, 40, 50])
  assert_eq(u8c[:2].to_array(), [10, 20])
  assert_eq(u8c[3:].to_array(), [40, 50])
  assert_eq(u8c.clamped_view(start=1, end=3).to_array(), [20, 99])

  // Other typed array element types share the same zero-copy clamped slicing
  let i8 = @ArrayBuffer.Int8Array::from_array([-10, -5, 0, 5][:])
  assert_eq(i8[1:3].to_array(), [-5, 0])

  let i16 = @ArrayBuffer.Int16Array::from_array([-100, 200, 300][:])
  assert_eq(i16[1:].to_array(), [200, 300])

  let u16 = @ArrayBuffer.Uint16Array::from_array([1, 2, 65535][:])
  assert_eq(u16[:2].to_array(), [1, 2])

  let i32 = @ArrayBuffer.Int32Array::from_array([10, 20, 30, 40][:])
  let i32_sub = i32[1:3]
  i32_sub[0] = 777
  assert_eq(i32[1], 777)

  let u32 = @ArrayBuffer.Uint32Array::from_array([1U, 2U, 0xFFFF_FFFFU][:])
  assert_eq(u32[1:3].to_array(), [2U, 0xFFFF_FFFFU])

  let f32 = @ArrayBuffer.Float32Array::from_array([1.5, 2.5, 3.5][:])
  assert_eq(f32[1:3].to_array(), [2.5, 3.5])

  let f64 = @ArrayBuffer.Float64Array::from_array([1.25, 2.5, 3.75][:])
  assert_eq(f64[-1:2].to_array(), [1.25, 2.5])

  let bi64 = @ArrayBuffer.BigInt64Array::from_array([-1L, 2L, 3L][:])
  assert_eq(bi64[1:3].to_array(), [2L, 3L])

  let bu64 = @ArrayBuffer.BigUint64Array::from_array(
    [1UL, 2UL, 0xFFFF_FFFF_FFFF_FFFFUL][:],
  )
  assert_eq(bu64[1:].to_array(), [2UL, 0xFFFF_FFFF_FFFF_FFFFUL])
}

///|
test "Float32Array bulk helpers: from_floats, copy_from_floats, copy_to_floats, from_array, to_array" {
  let floats : Array[Float] = [
    (0.25 : Float),
    (-1.5 : Float),
    (3.75 : Float),
    (8.125 : Float),
  ]
  let f32 = @ArrayBuffer.Float32Array::from_floats(floats[:])
  assert_eq(f32.length(), 4)
  assert_eq(f32.to_array(), [0.25, -1.5, 3.75, 8.125])

  // Sub-slice and empty from_floats / from_array
  let sub = @ArrayBuffer.Float32Array::from_floats(floats[1:3])
  assert_eq(sub.to_array(), [-1.5, 3.75])
  let empty_f = @ArrayBuffer.Float32Array::from_floats(([] : Array[Float])[:])
  assert_eq(empty_f.length(), 0)
  assert_eq(empty_f.to_array(), [])
  let empty_d = @ArrayBuffer.Float32Array::from_array(([] : Array[Double])[:])
  assert_eq(empty_d.length(), 0)
  assert_eq(empty_d.to_array(), [])

  // copy_from_floats with default offset, non-zero offset, sub-slice, and tail clamping
  let buf = @ArrayBuffer.Float32Array::new(5)
  buf.copy_from_floats([(1.0 : Float), (2.0 : Float)][:])
  buf.copy_from_floats(floats[1:4], dst_offset=2)
  assert_eq(buf.to_array(), [1.0, 2.0, -1.5, 3.75, 8.125])
  // Truncates cleanly when src extends past end
  buf.copy_from_floats(
    [(9.0 : Float), (10.0 : Float), (11.0 : Float)][:],
    dst_offset=3,
  )
  assert_eq(buf.to_array(), [1.0, 2.0, -1.5, 9.0, 10.0])
  // Out-of-bounds offset is a safe no-op
  buf.copy_from_floats([(99.0 : Float)][:], dst_offset=-1)
  buf.copy_from_floats([(99.0 : Float)][:], dst_offset=5)
  assert_eq(buf.to_array(), [1.0, 2.0, -1.5, 9.0, 10.0])

  // copy_to_floats with default offset, non-zero offset, larger/smaller dst, and OOB
  let dst_all = FixedArray::make(5, (0.0 : Float))
  assert_eq(buf.copy_to_floats(dst_all), 5)
  assert_eq(dst_all, [
    (1.0 : Float),
    (2.0 : Float),
    (-1.5 : Float),
    (9.0 : Float),
    (10.0 : Float),
  ])

  let dst_tail = FixedArray::make(4, (-1.0 : Float))
  assert_eq(buf.copy_to_floats(dst_tail, src_offset=3), 2)
  assert_eq(dst_tail[0], (9.0 : Float))
  assert_eq(dst_tail[1], (10.0 : Float))
  assert_eq(dst_tail[2], (-1.0 : Float))

  let dst_small = FixedArray::make(2, (0.0 : Float))
  assert_eq(buf.copy_to_floats(dst_small, src_offset=1), 2)
  assert_eq(dst_small, [(2.0 : Float), (-1.5 : Float)])

  assert_eq(buf.copy_to_floats(dst_small, src_offset=-1), 0)
  assert_eq(buf.copy_to_floats(dst_small, src_offset=5), 0)
}
