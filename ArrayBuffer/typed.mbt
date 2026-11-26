///|
/// - **Overlay**: stdlib-traits
fn check_index(len : Int32, index : Int32) -> Unit {
  if index < 0 || index >= len {
    abort("TypedArray index out of bounds: \{index} for length \{len}")
  }
}

///|
fn clamp_offset(offset : Int32, len : Int32) -> Int32 {
  if offset < 0 {
    0
  } else if offset > len {
    len
  } else {
    offset
  }
}

///|
fn[A : @JsRuntime.JsValue] typed_array_clamped_view(
  ta : A,
  len : Int32,
  start : Int32,
  end : Int32?,
) -> A {
  let lo = clamp_offset(start, len)
  let hi = match end {
    None => len
    Some(e) => clamp_offset(e, len)
  }
  let hi = if hi > lo { hi } else { lo }
  ta.as_any().call("subarray", [@JsRuntime.any(lo), @JsRuntime.any(hi)]).cast()
}

///|
fn raw_get_double(raw : @JsRuntime.Any, len : Int32, index : Int32) -> Double {
  check_index(len, index)
  raw.get_index(index).cast()
}

///|
fn raw_set_double(
  raw : @JsRuntime.Any,
  len : Int32,
  index : Int32,
  value : Double,
) -> Unit {
  check_index(len, index)
  raw.set(index.to_string(), @JsRuntime.any(value))
}

///|
fn raw_get_int(raw : @JsRuntime.Any, len : Int32, index : Int32) -> Int32 {
  check_index(len, index)
  @JsRuntime.to_int32(raw.get_index(index))
}

///|
fn raw_set_int(
  raw : @JsRuntime.Any,
  len : Int32,
  index : Int32,
  value : Int32,
) -> Unit {
  check_index(len, index)
  raw.set(index.to_string(), @JsRuntime.any(value))
}

///|
fn raw_get_uint(raw : @JsRuntime.Any, len : Int32, index : Int32) -> UInt32 {
  check_index(len, index)
  @JsRuntime.to_u32(raw.get_index(index))
}

///|
fn raw_set_uint(
  raw : @JsRuntime.Any,
  len : Int32,
  index : Int32,
  value : UInt32,
) -> Unit {
  check_index(len, index)
  raw.set(index.to_string(), @JsRuntime.u32_to_js(value))
}

///|
fn raw_get_i64(raw : @JsRuntime.Any, len : Int32, index : Int32) -> Int64 {
  check_index(len, index)
  @JsRuntime.num_to_i64_trunc(raw.get_index(index))
}

///|
fn raw_set_i64(
  raw : @JsRuntime.Any,
  len : Int32,
  index : Int32,
  value : Int64,
) -> Unit {
  check_index(len, index)
  raw.set(index.to_string(), @JsRuntime.i64_to_js(value))
}

///|
fn raw_get_u64(raw : @JsRuntime.Any, len : Int32, index : Int32) -> UInt64 {
  check_index(len, index)
  @JsRuntime.num_to_i64_trunc(raw.get_index(index)).reinterpret_as_uint64()
}

///|
fn raw_set_u64(
  raw : @JsRuntime.Any,
  len : Int32,
  index : Int32,
  value : UInt64,
) -> Unit {
  check_index(len, index)
  let bi = @JsRuntime.global_this()
    .get_prop("BigInt")
    .call("asUintN", [
      @JsRuntime.any(64),
      @JsRuntime.i64_to_js(value.reinterpret_as_int64()),
    ])
  raw.set(index.to_string(), bi)
}

///|
fn[A : @JsRuntime.JsValue, T] typed_array_from_array(
  ctor : (Int32) -> A raise @JsRuntime.JsError,
  values : ArrayView[T],
  write : (@JsRuntime.Any, Int32, Int32, T) -> Unit,
) -> A raise @JsRuntime.JsError {
  let len = values.length()
  let arr = ctor(len)
  let raw = arr.as_any()
  for i in 0..<len {
    write(raw, len, i, values[i])
  }
  arr
}

///|
fn[T] typed_array_to_array(
  raw : @JsRuntime.Any,
  len : Int32,
  read : (@JsRuntime.Any, Int32, Int32) -> T,
) -> Array[T] {
  Array::makei(len, fn(i) { read(raw, len, i) })
}

///|
/// Read the element at `index` from this `Float32Array`.
#alias("_[_]")
pub fn Float32Array::get(self : Float32Array, index : Int32) -> Double {
  raw_get_double(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Float32Array`.
#alias("_[_]=_")
pub fn Float32Array::set(
  self : Float32Array,
  index : Int32,
  value : Double,
) -> Unit {
  raw_set_double(self.as_any(), self.length(), index, value)
}

///|
/// Create a `Float32Array` copied from `values`.
pub fn Float32Array::from_array(
  values : ArrayView[Double],
) -> Float32Array raise @JsRuntime.JsError {
  typed_array_from_array(Float32Array::new, values, raw_set_double)
}

///|
/// Copy all elements of this `Float32Array` into a MoonBit `Array[Double]`.
pub fn Float32Array::to_array(self : Float32Array) -> Array[Double] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_double)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Float64Array`.
#alias("_[_]")
pub fn Float64Array::get(self : Float64Array, index : Int32) -> Double {
  raw_get_double(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Float64Array`.
#alias("_[_]=_")
pub fn Float64Array::set(
  self : Float64Array,
  index : Int32,
  value : Double,
) -> Unit {
  raw_set_double(self.as_any(), self.length(), index, value)
}

///|
/// Create a `Float64Array` copied from `values`.
pub fn Float64Array::from_array(
  values : ArrayView[Double],
) -> Float64Array raise @JsRuntime.JsError {
  typed_array_from_array(Float64Array::new, values, raw_set_double)
}

///|
/// Copy all elements of this `Float64Array` into a MoonBit `Array[Double]`.
pub fn Float64Array::to_array(self : Float64Array) -> Array[Double] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_double)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Int32Array`.
#alias("_[_]")
pub fn Int32Array::get(self : Int32Array, index : Int32) -> Int32 {
  raw_get_int(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Int32Array`.
#alias("_[_]=_")
pub fn Int32Array::set(self : Int32Array, index : Int32, value : Int32) -> Unit {
  raw_set_int(self.as_any(), self.length(), index, value)
}

///|
/// Create an `Int32Array` copied from `values`.
pub fn Int32Array::from_array(
  values : ArrayView[Int32],
) -> Int32Array raise @JsRuntime.JsError {
  typed_array_from_array(Int32Array::new, values, raw_set_int)
}

///|
/// Copy all elements of this `Int32Array` into a MoonBit `Array[Int]`.
pub fn Int32Array::to_array(self : Int32Array) -> Array[Int32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_int)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Uint8ClampedArray`.
#alias("_[_]")
pub fn Uint8ClampedArray::get(self : Uint8ClampedArray, index : Int32) -> Int32 {
  raw_get_int(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Uint8ClampedArray`.
#alias("_[_]=_")
pub fn Uint8ClampedArray::set(
  self : Uint8ClampedArray,
  index : Int32,
  value : Int32,
) -> Unit {
  raw_set_int(self.as_any(), self.length(), index, value)
}

///|
/// Create a `Uint8ClampedArray` copied from `values`.
pub fn Uint8ClampedArray::from_array(
  values : ArrayView[Int32],
) -> Uint8ClampedArray raise @JsRuntime.JsError {
  typed_array_from_array(Uint8ClampedArray::new, values, raw_set_int)
}

///|
/// Copy all elements of this `Uint8ClampedArray` into a MoonBit `Array[Int]`.
pub fn Uint8ClampedArray::to_array(self : Uint8ClampedArray) -> Array[Int32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_int)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Int8Array`.
#alias("_[_]")
pub fn Int8Array::get(self : Int8Array, index : Int32) -> Int32 {
  raw_get_int(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Int8Array`.
#alias("_[_]=_")
pub fn Int8Array::set(self : Int8Array, index : Int32, value : Int32) -> Unit {
  raw_set_int(self.as_any(), self.length(), index, value)
}

///|
/// Create an `Int8Array` copied from `values`.
pub fn Int8Array::from_array(
  values : ArrayView[Int32],
) -> Int8Array raise @JsRuntime.JsError {
  typed_array_from_array(Int8Array::new, values, raw_set_int)
}

///|
/// Copy all elements of this `Int8Array` into a MoonBit `Array[Int]`.
pub fn Int8Array::to_array(self : Int8Array) -> Array[Int32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_int)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Int16Array`.
#alias("_[_]")
pub fn Int16Array::get(self : Int16Array, index : Int32) -> Int32 {
  raw_get_int(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Int16Array`.
#alias("_[_]=_")
pub fn Int16Array::set(self : Int16Array, index : Int32, value : Int32) -> Unit {
  raw_set_int(self.as_any(), self.length(), index, value)
}

///|
/// Create an `Int16Array` copied from `values`.
pub fn Int16Array::from_array(
  values : ArrayView[Int32],
) -> Int16Array raise @JsRuntime.JsError {
  typed_array_from_array(Int16Array::new, values, raw_set_int)
}

///|
/// Copy all elements of this `Int16Array` into a MoonBit `Array[Int]`.
pub fn Int16Array::to_array(self : Int16Array) -> Array[Int32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_int)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Uint16Array`.
#alias("_[_]")
pub fn Uint16Array::get(self : Uint16Array, index : Int32) -> Int32 {
  raw_get_int(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Uint16Array`.
#alias("_[_]=_")
pub fn Uint16Array::set(
  self : Uint16Array,
  index : Int32,
  value : Int32,
) -> Unit {
  raw_set_int(self.as_any(), self.length(), index, value)
}

///|
/// Create a `Uint16Array` copied from `values`.
pub fn Uint16Array::from_array(
  values : ArrayView[Int32],
) -> Uint16Array raise @JsRuntime.JsError {
  typed_array_from_array(Uint16Array::new, values, raw_set_int)
}

///|
/// Copy all elements of this `Uint16Array` into a MoonBit `Array[Int]`.
pub fn Uint16Array::to_array(self : Uint16Array) -> Array[Int32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_int)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `Uint32Array`.
#alias("_[_]")
pub fn Uint32Array::get(self : Uint32Array, index : Int32) -> UInt32 {
  raw_get_uint(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `Uint32Array`.
#alias("_[_]=_")
pub fn Uint32Array::set(
  self : Uint32Array,
  index : Int32,
  value : UInt32,
) -> Unit {
  raw_set_uint(self.as_any(), self.length(), index, value)
}

///|
/// Create a `Uint32Array` copied from `values`.
pub fn Uint32Array::from_array(
  values : ArrayView[UInt32],
) -> Uint32Array raise @JsRuntime.JsError {
  typed_array_from_array(Uint32Array::new, values, raw_set_uint)
}

///|
/// Copy all elements of this `Uint32Array` into a MoonBit `Array[UInt]`.
pub fn Uint32Array::to_array(self : Uint32Array) -> Array[UInt32] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_uint)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `BigInt64Array`.
#alias("_[_]")
pub fn BigInt64Array::get(self : BigInt64Array, index : Int32) -> Int64 {
  raw_get_i64(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `BigInt64Array`.
#alias("_[_]=_")
pub fn BigInt64Array::set(
  self : BigInt64Array,
  index : Int32,
  value : Int64,
) -> Unit {
  raw_set_i64(self.as_any(), self.length(), index, value)
}

///|
/// Create a `BigInt64Array` copied from `values`.
pub fn BigInt64Array::from_array(
  values : ArrayView[Int64],
) -> BigInt64Array raise @JsRuntime.JsError {
  typed_array_from_array(BigInt64Array::new, values, raw_set_i64)
}

///|
/// Copy all elements of this `BigInt64Array` into a MoonBit `Array[Int64]`.
pub fn BigInt64Array::to_array(self : BigInt64Array) -> Array[Int64] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_i64)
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
  typed_array_clamped_view(self, self.length(), start, end)
}

///|
/// Read the element at `index` from this `BigUint64Array`.
#alias("_[_]")
pub fn BigUint64Array::get(self : BigUint64Array, index : Int32) -> UInt64 {
  raw_get_u64(self.as_any(), self.length(), index)
}

///|
/// Write `value` to `index` in this `BigUint64Array`.
#alias("_[_]=_")
pub fn BigUint64Array::set(
  self : BigUint64Array,
  index : Int32,
  value : UInt64,
) -> Unit {
  raw_set_u64(self.as_any(), self.length(), index, value)
}

///|
/// Create a `BigUint64Array` copied from `values`.
pub fn BigUint64Array::from_array(
  values : ArrayView[UInt64],
) -> BigUint64Array raise @JsRuntime.JsError {
  typed_array_from_array(BigUint64Array::new, values, raw_set_u64)
}

///|
/// Copy all elements of this `BigUint64Array` into a MoonBit `Array[UInt64]`.
pub fn BigUint64Array::to_array(self : BigUint64Array) -> Array[UInt64] {
  typed_array_to_array(self.as_any(), self.length(), raw_get_u64)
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
  typed_array_clamped_view(self, self.length(), start, end)
}
