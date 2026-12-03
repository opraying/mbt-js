///|
/// - **Overlay**: stdlib-traits
fn[A : @JsRuntime.JsValue] typed_array_clamped_view(
  ta : A,
  start : Int32,
  end : Int32?,
) -> A {
  @JsRuntime.typed_array_clamped_subarray(ta.as_any(), start, end).cast()
}

///|
/// Read the element at `index` from this `Float32Array`.
#alias("_[_]")
pub fn Float32Array::get(self : Float32Array, index : Int32) -> Double {
  @JsRuntime.typed_array_get_double(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Float32Array`.
#alias("_[_]=_")
pub fn Float32Array::set(
  self : Float32Array,
  index : Int32,
  value : Double,
) -> Unit {
  @JsRuntime.typed_array_set_double(self.as_any(), index, value)
}

///|
/// Create a `Float32Array` copied from `values`.
pub fn Float32Array::from_array(
  values : ArrayView[Double],
) -> Float32Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.float32_array_from_doubles(fixed))
}

///|
/// Copy all elements of this `Float32Array` into a MoonBit `Array[Double]`.
pub fn Float32Array::to_array(self : Float32Array) -> Array[Double] {
  @JsRuntime.typed_array_to_doubles(self.as_any())
}

///|
/// Create a `Float32Array` copied from `values` (`ArrayView[Float]`) in one FFI call.
pub fn Float32Array::from_floats(
  values : ArrayView[Float],
) -> Float32Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.float32_array_from_floats(fixed))
}

///|
/// Bulk-copy elements from `src` into this `Float32Array` starting at `dst_offset`.
pub fn Float32Array::copy_from_floats(
  self : Float32Array,
  src : ArrayView[Float],
  dst_offset~ : Int32 = 0,
) -> Unit {
  if src.length() == 0 {
    return
  }
  let fixed = FixedArray::from_array(src)
  @JsRuntime.float32_array_copy_from_floats(self.as_any(), fixed, dst_offset)
}

///|
/// Bulk-copy elements from this `Float32Array` starting at `src_offset` into `dst`,
/// returning the number of elements copied.
pub fn Float32Array::copy_to_floats(
  self : Float32Array,
  dst : FixedArray[Float],
  src_offset~ : Int32 = 0,
) -> Int32 {
  @JsRuntime.float32_array_copy_to_floats(self.as_any(), dst, src_offset)
}

///|
/// Return a zero-copy `Float32Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Float32Array::clamped_view(
  self : Float32Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Float32Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Float64Array`.
#alias("_[_]")
pub fn Float64Array::get(self : Float64Array, index : Int32) -> Double {
  @JsRuntime.typed_array_get_double(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Float64Array`.
#alias("_[_]=_")
pub fn Float64Array::set(
  self : Float64Array,
  index : Int32,
  value : Double,
) -> Unit {
  @JsRuntime.typed_array_set_double(self.as_any(), index, value)
}

///|
/// Create a `Float64Array` copied from `values`.
pub fn Float64Array::from_array(
  values : ArrayView[Double],
) -> Float64Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.float64_array_from_doubles(fixed))
}

///|
/// Copy all elements of this `Float64Array` into a MoonBit `Array[Double]`.
pub fn Float64Array::to_array(self : Float64Array) -> Array[Double] {
  @JsRuntime.typed_array_to_doubles(self.as_any())
}

///|
/// Return a zero-copy `Float64Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Float64Array::clamped_view(
  self : Float64Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Float64Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Int32Array`.
#alias("_[_]")
pub fn Int32Array::get(self : Int32Array, index : Int32) -> Int32 {
  @JsRuntime.typed_array_get_int(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Int32Array`.
#alias("_[_]=_")
pub fn Int32Array::set(self : Int32Array, index : Int32, value : Int32) -> Unit {
  @JsRuntime.typed_array_set_int(self.as_any(), index, value)
}

///|
/// Create an `Int32Array` copied from `values`.
pub fn Int32Array::from_array(
  values : ArrayView[Int32],
) -> Int32Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.int32_array_from_ints(fixed))
}

///|
/// Copy all elements of this `Int32Array` into a MoonBit `Array[Int]`.
pub fn Int32Array::to_array(self : Int32Array) -> Array[Int32] {
  @JsRuntime.typed_array_to_ints(self.as_any())
}

///|
/// Return a zero-copy `Int32Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Int32Array::clamped_view(
  self : Int32Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Int32Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Uint8ClampedArray`.
#alias("_[_]")
pub fn Uint8ClampedArray::get(self : Uint8ClampedArray, index : Int32) -> Int32 {
  @JsRuntime.typed_array_get_int(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Uint8ClampedArray`.
#alias("_[_]=_")
pub fn Uint8ClampedArray::set(
  self : Uint8ClampedArray,
  index : Int32,
  value : Int32,
) -> Unit {
  @JsRuntime.typed_array_set_int(self.as_any(), index, value)
}

///|
/// Create a `Uint8ClampedArray` copied from `values`.
pub fn Uint8ClampedArray::from_array(
  values : ArrayView[Int32],
) -> Uint8ClampedArray raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.uint8_clamped_array_from_ints(fixed))
}

///|
/// Copy all elements of this `Uint8ClampedArray` into a MoonBit `Array[Int]`.
pub fn Uint8ClampedArray::to_array(self : Uint8ClampedArray) -> Array[Int32] {
  @JsRuntime.typed_array_to_ints(self.as_any())
}

///|
/// Return a zero-copy `Uint8ClampedArray` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Uint8ClampedArray::clamped_view(
  self : Uint8ClampedArray,
  start~ : Int32 = 0,
  end? : Int32,
) -> Uint8ClampedArray {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Int8Array`.
#alias("_[_]")
pub fn Int8Array::get(self : Int8Array, index : Int32) -> Int32 {
  @JsRuntime.typed_array_get_int(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Int8Array`.
#alias("_[_]=_")
pub fn Int8Array::set(self : Int8Array, index : Int32, value : Int32) -> Unit {
  @JsRuntime.typed_array_set_int(self.as_any(), index, value)
}

///|
/// Create an `Int8Array` copied from `values`.
pub fn Int8Array::from_array(
  values : ArrayView[Int32],
) -> Int8Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.int8_array_from_ints(fixed))
}

///|
/// Copy all elements of this `Int8Array` into a MoonBit `Array[Int]`.
pub fn Int8Array::to_array(self : Int8Array) -> Array[Int32] {
  @JsRuntime.typed_array_to_ints(self.as_any())
}

///|
/// Return a zero-copy `Int8Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Int8Array::clamped_view(
  self : Int8Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Int8Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Int16Array`.
#alias("_[_]")
pub fn Int16Array::get(self : Int16Array, index : Int32) -> Int32 {
  @JsRuntime.typed_array_get_int(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Int16Array`.
#alias("_[_]=_")
pub fn Int16Array::set(self : Int16Array, index : Int32, value : Int32) -> Unit {
  @JsRuntime.typed_array_set_int(self.as_any(), index, value)
}

///|
/// Create an `Int16Array` copied from `values`.
pub fn Int16Array::from_array(
  values : ArrayView[Int32],
) -> Int16Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.int16_array_from_ints(fixed))
}

///|
/// Copy all elements of this `Int16Array` into a MoonBit `Array[Int]`.
pub fn Int16Array::to_array(self : Int16Array) -> Array[Int32] {
  @JsRuntime.typed_array_to_ints(self.as_any())
}

///|
/// Return a zero-copy `Int16Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Int16Array::clamped_view(
  self : Int16Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Int16Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Uint16Array`.
#alias("_[_]")
pub fn Uint16Array::get(self : Uint16Array, index : Int32) -> Int32 {
  @JsRuntime.typed_array_get_int(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Uint16Array`.
#alias("_[_]=_")
pub fn Uint16Array::set(
  self : Uint16Array,
  index : Int32,
  value : Int32,
) -> Unit {
  @JsRuntime.typed_array_set_int(self.as_any(), index, value)
}

///|
/// Create a `Uint16Array` copied from `values`.
pub fn Uint16Array::from_array(
  values : ArrayView[Int32],
) -> Uint16Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.uint16_array_from_ints(fixed))
}

///|
/// Copy all elements of this `Uint16Array` into a MoonBit `Array[Int]`.
pub fn Uint16Array::to_array(self : Uint16Array) -> Array[Int32] {
  @JsRuntime.typed_array_to_ints(self.as_any())
}

///|
/// Return a zero-copy `Uint16Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Uint16Array::clamped_view(
  self : Uint16Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Uint16Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `Uint32Array`.
#alias("_[_]")
pub fn Uint32Array::get(self : Uint32Array, index : Int32) -> UInt32 {
  @JsRuntime.typed_array_get_uint(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `Uint32Array`.
#alias("_[_]=_")
pub fn Uint32Array::set(
  self : Uint32Array,
  index : Int32,
  value : UInt32,
) -> Unit {
  @JsRuntime.typed_array_set_uint(self.as_any(), index, value)
}

///|
/// Create a `Uint32Array` copied from `values`.
pub fn Uint32Array::from_array(
  values : ArrayView[UInt32],
) -> Uint32Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.uint32_array_from_uints(fixed))
}

///|
/// Copy all elements of this `Uint32Array` into a MoonBit `Array[UInt]`.
pub fn Uint32Array::to_array(self : Uint32Array) -> Array[UInt32] {
  @JsRuntime.typed_array_to_uints(self.as_any())
}

///|
/// Return a zero-copy `Uint32Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn Uint32Array::clamped_view(
  self : Uint32Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> Uint32Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `BigInt64Array`.
#alias("_[_]")
pub fn BigInt64Array::get(self : BigInt64Array, index : Int32) -> Int64 {
  @JsRuntime.typed_array_get_i64(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `BigInt64Array`.
#alias("_[_]=_")
pub fn BigInt64Array::set(
  self : BigInt64Array,
  index : Int32,
  value : Int64,
) -> Unit {
  @JsRuntime.typed_array_set_i64(self.as_any(), index, value)
}

///|
/// Create a `BigInt64Array` copied from `values`.
pub fn BigInt64Array::from_array(
  values : ArrayView[Int64],
) -> BigInt64Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.bigint64_array_from_i64s(fixed))
}

///|
/// Copy all elements of this `BigInt64Array` into a MoonBit `Array[Int64]`.
pub fn BigInt64Array::to_array(self : BigInt64Array) -> Array[Int64] {
  @JsRuntime.typed_array_to_i64s(self.as_any())
}

///|
/// Return a zero-copy `BigInt64Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn BigInt64Array::clamped_view(
  self : BigInt64Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> BigInt64Array {
  typed_array_clamped_view(self, start, end)
}

///|
/// Read the element at `index` from this `BigUint64Array`.
#alias("_[_]")
pub fn BigUint64Array::get(self : BigUint64Array, index : Int32) -> UInt64 {
  @JsRuntime.typed_array_get_u64(self.as_any(), index)
}

///|
/// Write `value` to `index` in this `BigUint64Array`.
#alias("_[_]=_")
pub fn BigUint64Array::set(
  self : BigUint64Array,
  index : Int32,
  value : UInt64,
) -> Unit {
  @JsRuntime.typed_array_set_u64(self.as_any(), index, value)
}

///|
/// Create a `BigUint64Array` copied from `values`.
pub fn BigUint64Array::from_array(
  values : ArrayView[UInt64],
) -> BigUint64Array raise @JsRuntime.JsError {
  let fixed = FixedArray::from_array(values)
  @JsRuntime.from_any(@JsRuntime.biguint64_array_from_u64s(fixed))
}

///|
/// Copy all elements of this `BigUint64Array` into a MoonBit `Array[UInt64]`.
pub fn BigUint64Array::to_array(self : BigUint64Array) -> Array[UInt64] {
  @JsRuntime.typed_array_to_u64s(self.as_any())
}

///|
/// Return a zero-copy `BigUint64Array` view (`subarray`) sharing the underlying
/// buffer with clamped MoonBit bounds (`start` defaults to `0`, `end` to `length`).
#alias("_[_:_]")
pub fn BigUint64Array::clamped_view(
  self : BigUint64Array,
  start~ : Int32 = 0,
  end? : Int32,
) -> BigUint64Array {
  typed_array_clamped_view(self, start, end)
}
