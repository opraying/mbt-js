///|
/// Low-level `extern "js"` TypedArray element access and bulk copy helpers kept
/// in `JsRuntime` so `ArrayBuffer` and `WebAudio` contain zero `extern "js"`
/// declarations.

///|
extern "js" fn ffi_typed_array_get_checked(ta : Any, index : Int32) -> Any =
  #| (ta, index) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   return ta[index];
  #| }

///|
extern "js" fn ffi_typed_array_set_checked(
  ta : Any,
  index : Int32,
  value : Any,
) -> Unit =
  #| (ta, index, value) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   ta[index] = value;
  #| }

///|
/// Bounds-checked numeric-index read of a `Double` element from a JS TypedArray.
pub extern "js" fn typed_array_get_double(ta : Any, index : Int32) -> Double =
  #| (ta, index) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   return ta[index];
  #| }

///|
/// Bounds-checked numeric-index write of a `Double` element into a JS TypedArray.
pub extern "js" fn typed_array_set_double(
  ta : Any,
  index : Int32,
  value : Double,
) -> Unit =
  #| (ta, index, value) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   ta[index] = value;
  #| }

///|
/// Bounds-checked numeric-index read of a signed 32-bit integer element from a JS TypedArray.
pub fn typed_array_get_int(ta : Any, index : Int32) -> Int32 {
  to_int32(ffi_typed_array_get_checked(ta, index))
}

///|
/// Bounds-checked numeric-index write of a signed 32-bit integer element into a JS TypedArray.
pub extern "js" fn typed_array_set_int(
  ta : Any,
  index : Int32,
  value : Int32,
) -> Unit =
  #| (ta, index, value) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   ta[index] = value;
  #| }

///|
/// Bounds-checked numeric-index read of an unsigned 32-bit integer element from a JS TypedArray.
pub fn typed_array_get_uint(ta : Any, index : Int32) -> UInt32 {
  to_u32(ffi_typed_array_get_checked(ta, index))
}

///|
/// Bounds-checked numeric-index write of an unsigned 32-bit integer element into a JS TypedArray.
pub fn typed_array_set_uint(ta : Any, index : Int32, value : UInt32) -> Unit {
  ffi_typed_array_set_checked(ta, index, u32_to_js(value))
}

///|
/// Bounds-checked numeric-index read of a signed 64-bit integer element from a `BigInt64Array`.
pub fn typed_array_get_i64(ta : Any, index : Int32) -> Int64 {
  num_to_i64_trunc(ffi_typed_array_get_checked(ta, index))
}

///|
/// Bounds-checked numeric-index write of a signed 64-bit integer element into a `BigInt64Array`.
pub fn typed_array_set_i64(ta : Any, index : Int32, value : Int64) -> Unit {
  ffi_typed_array_set_checked(ta, index, i64_to_js(value))
}

///|
/// Bounds-checked numeric-index read of an unsigned 64-bit integer element from a `BigUint64Array`.
pub fn typed_array_get_u64(ta : Any, index : Int32) -> UInt64 {
  num_to_i64_trunc(ffi_typed_array_get_checked(ta, index)).reinterpret_as_uint64()
}

///|
extern "js" fn ffi_typed_array_set_u64(
  ta : Any,
  index : Int32,
  signed_bi : Any,
) -> Unit =
  #| (ta, index, signed_bi) => {
  #|   if (index < 0 || index >= ta.length) {
  #|     throw new RangeError(`TypedArray index out of bounds: ${index} for length ${ta.length}`);
  #|   }
  #|   ta[index] = BigInt.asUintN(64, signed_bi);
  #| }

///|
/// Bounds-checked numeric-index write of an unsigned 64-bit integer element into a `BigUint64Array`.
pub fn typed_array_set_u64(ta : Any, index : Int32, value : UInt64) -> Unit {
  ffi_typed_array_set_u64(ta, index, i64_to_js(value.reinterpret_as_int64()))
}

///|
extern "js" fn ffi_typed_array_clamped_subarray(
  ta : Any,
  start : Int32,
  has_end : Bool,
  end : Int32,
) -> Any =
  #| (ta, start, has_end, end) => {
  #|   const len = ta.length | 0;
  #|   const lo = start < 0 ? 0 : start > len ? len : start;
  #|   const hi0 = has_end ? (end < 0 ? 0 : end > len ? len : end) : len;
  #|   const hi = hi0 > lo ? hi0 : lo;
  #|   return ta.subarray(lo, hi);
  #| }

///|
/// Return a zero-copy `subarray(lo, hi)` with clamped MoonBit bounds in one FFI call.
pub fn typed_array_clamped_subarray(
  ta : Any,
  start : Int32,
  end : Int32?,
) -> Any {
  match end {
    None => ffi_typed_array_clamped_subarray(ta, start, false, 0)
    Some(e) => ffi_typed_array_clamped_subarray(ta, start, true, e)
  }
}

///|
extern "js" fn ffi_float32_array_from_doubles(src : FixedArray[Double]) -> Any =
  #| (src) => new Float32Array(src)

///|
/// Bulk-construct a JS `Float32Array` (`Any`) from `FixedArray[Double]` in one FFI call.
pub fn float32_array_from_doubles(
  src : FixedArray[Double],
) -> Any raise JsError {
  try_sync(fn() { ffi_float32_array_from_doubles(src) })
}

///|
extern "js" fn ffi_float64_array_from_doubles(src : FixedArray[Double]) -> Any =
  #| (src) => new Float64Array(src)

///|
/// Bulk-construct a JS `Float64Array` (`Any`) from `FixedArray[Double]` in one FFI call.
pub fn float64_array_from_doubles(
  src : FixedArray[Double],
) -> Any raise JsError {
  try_sync(fn() { ffi_float64_array_from_doubles(src) })
}

///|
extern "js" fn ffi_float32_array_from_floats(src : FixedArray[Float]) -> Any =
  #| (src) => new Float32Array(src)

///|
/// Bulk-construct a JS `Float32Array` (`Any`) from `FixedArray[Float]` in one FFI call.
pub fn float32_array_from_floats(src : FixedArray[Float]) -> Any raise JsError {
  try_sync(fn() { ffi_float32_array_from_floats(src) })
}

///|
extern "js" fn ffi_float32_array_copy_from_floats(
  ta : Any,
  src : FixedArray[Float],
  dst_offset : Int32,
) -> Unit =
  #| (ta, src, dst_offset) => {
  #|   if (dst_offset < 0 || dst_offset >= ta.length || src.length === 0) return;
  #|   const avail = ta.length - dst_offset;
  #|   const n = src.length < avail ? src.length : avail;
  #|   for (let i = 0; i < n; i++) ta[dst_offset + i] = src[i];
  #| }

///|
/// Bulk-copy elements from `src` into a JS `Float32Array` starting at `dst_offset`.
pub fn float32_array_copy_from_floats(
  ta : Any,
  src : FixedArray[Float],
  dst_offset : Int32,
) -> Unit {
  ffi_float32_array_copy_from_floats(ta, src, dst_offset)
}

///|
extern "js" fn ffi_float32_array_copy_to_floats(
  ta : Any,
  dst : FixedArray[Float],
  src_offset : Int32,
) -> Any =
  #| (ta, dst, src_offset) => {
  #|   if (src_offset < 0 || src_offset >= ta.length || dst.length === 0) return 0;
  #|   const avail = ta.length - src_offset;
  #|   const n = dst.length < avail ? dst.length : avail;
  #|   for (let i = 0; i < n; i++) dst[i] = Math.fround(ta[src_offset + i]);
  #|   return n | 0;
  #| }

///|
/// Bulk-copy elements from a JS `Float32Array` starting at `src_offset` into `dst`,
/// returning the number of elements copied.
pub fn float32_array_copy_to_floats(
  ta : Any,
  dst : FixedArray[Float],
  src_offset : Int32,
) -> Int32 {
  to_int32(ffi_float32_array_copy_to_floats(ta, dst, src_offset))
}

///|
/// Bulk-copy elements from a JS numeric array-like (`Float32Array`) into `dst`.
pub extern "js" fn typed_array_copy_f32_to_doubles(
  raw : Any,
  dst : FixedArray[Double],
) -> Unit =
  #| (raw, dst) => {
  #|   const srcLen = raw && typeof raw.length === "number" && raw.length > 0 ? (raw.length | 0) : 0;
  #|   const n = srcLen < dst.length ? srcLen : dst.length;
  #|   for (let i = 0; i < n; i++) dst[i] = raw[i];
  #| }

///|
/// Bulk-copy elements from a JS numeric array-like (`Float32Array`) into `dst`.
pub extern "js" fn typed_array_copy_f32_to_floats(
  raw : Any,
  dst : FixedArray[Float],
) -> Unit =
  #| (raw, dst) => {
  #|   const srcLen = raw && typeof raw.length === "number" && raw.length > 0 ? (raw.length | 0) : 0;
  #|   const n = srcLen < dst.length ? srcLen : dst.length;
  #|   for (let i = 0; i < n; i++) dst[i] = Math.fround(raw[i]);
  #| }

///|
/// Bulk-read a JS numeric array-like (`Float32Array`) into a `FixedArray[Double]`.
pub extern "js" fn typed_array_read_f32_as_doubles(
  raw : Any,
) -> FixedArray[Double] =
  #| (raw) => {
  #|   const n = raw && typeof raw.length === "number" && raw.length > 0 ? (raw.length | 0) : 0;
  #|   const out = new Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = raw[i];
  #|   return out;
  #| }

///|
/// Bulk-read a JS numeric array-like (`Float32Array`) into a `FixedArray[Float]`.
pub extern "js" fn typed_array_read_f32_as_floats(
  raw : Any,
) -> FixedArray[Float] =
  #| (raw) => {
  #|   const n = raw && typeof raw.length === "number" && raw.length > 0 ? (raw.length | 0) : 0;
  #|   const out = new Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = Math.fround(raw[i]);
  #|   return out;
  #| }

///|
extern "js" fn ffi_int8_array_from_ints(src : FixedArray[Int32]) -> Any =
  #| (src) => new Int8Array(src)

///|
/// Bulk-construct a JS `Int8Array` (`Any`) from `FixedArray[Int32]` in one FFI call.
pub fn int8_array_from_ints(src : FixedArray[Int32]) -> Any raise JsError {
  try_sync(fn() { ffi_int8_array_from_ints(src) })
}

///|
extern "js" fn ffi_uint8_clamped_array_from_ints(
  src : FixedArray[Int32],
) -> Any =
  #| (src) => new Uint8ClampedArray(src)

///|
/// Bulk-construct a JS `Uint8ClampedArray` (`Any`) from `FixedArray[Int32]` in one FFI call.
pub fn uint8_clamped_array_from_ints(
  src : FixedArray[Int32],
) -> Any raise JsError {
  try_sync(fn() { ffi_uint8_clamped_array_from_ints(src) })
}

///|
extern "js" fn ffi_int16_array_from_ints(src : FixedArray[Int32]) -> Any =
  #| (src) => new Int16Array(src)

///|
/// Bulk-construct a JS `Int16Array` (`Any`) from `FixedArray[Int32]` in one FFI call.
pub fn int16_array_from_ints(src : FixedArray[Int32]) -> Any raise JsError {
  try_sync(fn() { ffi_int16_array_from_ints(src) })
}

///|
extern "js" fn ffi_uint16_array_from_ints(src : FixedArray[Int32]) -> Any =
  #| (src) => new Uint16Array(src)

///|
/// Bulk-construct a JS `Uint16Array` (`Any`) from `FixedArray[Int32]` in one FFI call.
pub fn uint16_array_from_ints(src : FixedArray[Int32]) -> Any raise JsError {
  try_sync(fn() { ffi_uint16_array_from_ints(src) })
}

///|
extern "js" fn ffi_int32_array_from_ints(src : FixedArray[Int32]) -> Any =
  #| (src) => new Int32Array(src)

///|
/// Bulk-construct a JS `Int32Array` (`Any`) from `FixedArray[Int32]` in one FFI call.
pub fn int32_array_from_ints(src : FixedArray[Int32]) -> Any raise JsError {
  try_sync(fn() { ffi_int32_array_from_ints(src) })
}

///|
extern "js" fn ffi_uint32_array_from_uints(src : Any) -> Any =
  #| (src) => {
  #|   const n = src.length;
  #|   const out = new Uint32Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = src[i] >>> 0;
  #|   return out;
  #| }

///|
/// Bulk-construct a JS `Uint32Array` (`Any`) from `FixedArray[UInt32]` in one FFI call.
pub fn uint32_array_from_uints(src : FixedArray[UInt32]) -> Any raise JsError {
  try_sync(fn() { ffi_uint32_array_from_uints(any(src)) })
}

///|
extern "js" fn ffi_bigint64_array_from_i64s(src : Any) -> Any =
  #| (src) => {
  #|   const n = src.length;
  #|   const out = new BigInt64Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = BigInt.asIntN(64, src[i]);
  #|   return out;
  #| }

///|
/// Bulk-construct a JS `BigInt64Array` (`Any`) from `FixedArray[Int64]` in one FFI call.
pub fn bigint64_array_from_i64s(src : FixedArray[Int64]) -> Any raise JsError {
  try_sync(fn() { ffi_bigint64_array_from_i64s(any(src)) })
}

///|
extern "js" fn ffi_biguint64_array_from_u64s(src : Any) -> Any =
  #| (src) => {
  #|   const n = src.length;
  #|   const out = new BigUint64Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = BigInt.asUintN(64, src[i]);
  #|   return out;
  #| }

///|
/// Bulk-construct a JS `BigUint64Array` (`Any`) from `FixedArray[UInt64]` in one FFI call.
pub fn biguint64_array_from_u64s(src : FixedArray[UInt64]) -> Any raise JsError {
  try_sync(fn() { ffi_biguint64_array_from_u64s(any(src)) })
}

///|
extern "js" fn ffi_typed_array_to_doubles(ta : Any) -> FixedArray[Double] =
  #| (ta) => {
  #|   const n = ta.length;
  #|   const out = new Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = ta[i];
  #|   return out;
  #| }

///|
/// Bulk-copy all elements of a floating-point JS TypedArray into an `Array[Double]`.
pub fn typed_array_to_doubles(ta : Any) -> Array[Double] {
  Array::from_fixed_array(ffi_typed_array_to_doubles(ta))
}

///|
extern "js" fn ffi_typed_array_to_ints(ta : Any) -> Any =
  #| (ta) => {
  #|   const n = ta.length;
  #|   const out = new Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = ta[i] | 0;
  #|   return out;
  #| }

///|
/// Bulk-copy all elements of an integer JS TypedArray into an `Array[Int32]`.
pub fn typed_array_to_ints(ta : Any) -> Array[Int32] {
  let fixed : FixedArray[Int32] = from_any(ffi_typed_array_to_ints(ta))
  Array::from_fixed_array(fixed)
}

///|
/// Bulk-copy all elements of a `Uint32Array` into an `Array[UInt32]`.
pub fn typed_array_to_uints(ta : Any) -> Array[UInt32] {
  let fixed : FixedArray[UInt32] = from_any(ffi_typed_array_to_ints(ta))
  Array::from_fixed_array(fixed)
}

///|
extern "js" fn ffi_typed_array_to_bigints(ta : Any) -> Any =
  #| (ta) => {
  #|   const n = ta.length;
  #|   const out = new Array(n);
  #|   for (let i = 0; i < n; i++) out[i] = BigInt.asUintN(64, ta[i]);
  #|   return out;
  #| }

///|
/// Bulk-copy all elements of a `BigInt64Array` into an `Array[Int64]`.
pub fn typed_array_to_i64s(ta : Any) -> Array[Int64] {
  let fixed : FixedArray[Int64] = from_any(ffi_typed_array_to_bigints(ta))
  Array::from_fixed_array(fixed)
}

///|
/// Bulk-copy all elements of a `BigUint64Array` into an `Array[UInt64]`.
pub fn typed_array_to_u64s(ta : Any) -> Array[UInt64] {
  let fixed : FixedArray[UInt64] = from_any(ffi_typed_array_to_bigints(ta))
  Array::from_fixed_array(fixed)
}
