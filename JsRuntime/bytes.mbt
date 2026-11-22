///|
/// Safe `Bytes` <-> JS `Uint8Array` / `ArrayBuffer` conversion helpers.
/// MoonBit `Bytes` is immutable; every conversion copies at the boundary when
/// aliasing could mutate a `Bytes` value.

///|
extern "js" fn ffi_bytes_to_uint8_array(bytes : Bytes) -> Any =
  #| (bytes) => new Uint8Array(bytes)

///|
/// Copy `bytes` into a fresh JS `Uint8Array` (`Any`) so JS mutations do not
/// modify the MoonBit `Bytes`.
pub fn bytes_to_uint8_array(bytes : Bytes) -> Any {
  ffi_bytes_to_uint8_array(bytes)
}

///|
extern "js" fn ffi_bytes_from_uint8_array(view : Any) -> Bytes =
  #| (view) => {
  #|   if (view instanceof Uint8Array) return new Uint8Array(view);
  #|   if (ArrayBuffer.isView(view)) {
  #|     return new Uint8Array(new Uint8Array(view.buffer, view.byteOffset, view.byteLength));
  #|   }
  #|   throw new TypeError("expected Uint8Array or ArrayBufferView");
  #| }

///|
/// Copy a JS `Uint8Array` or `ArrayBufferView` into an immutable MoonBit `Bytes`.
/// Raises `JsError` (`TypeError`) for non-view values.
pub fn bytes_from_uint8_array(view : Any) -> Bytes raise JsError {
  from_any(try_sync(fn() { any(ffi_bytes_from_uint8_array(view)) }))
}

///|
extern "js" fn ffi_bytes_to_array_buffer(bytes : Bytes) -> Any =
  #| (bytes) => new Uint8Array(bytes).buffer

///|
/// Copy `bytes` into a fresh JS `ArrayBuffer` (`Any`).
pub fn bytes_to_array_buffer(bytes : Bytes) -> Any {
  ffi_bytes_to_array_buffer(bytes)
}

///|
extern "js" fn ffi_bytes_from_array_buffer(buf : Any) -> Bytes =
  #| (buf) => {
  #|   if (buf instanceof ArrayBuffer || (typeof SharedArrayBuffer === "function" && buf instanceof SharedArrayBuffer)) {
  #|     return new Uint8Array(new Uint8Array(buf));
  #|   }
  #|   throw new TypeError("expected ArrayBuffer");
  #| }

///|
/// Copy a JS `ArrayBuffer` (or `SharedArrayBuffer`) into an immutable MoonBit `Bytes`.
/// Raises `JsError` (`TypeError`) for non-buffer values.
pub fn bytes_from_array_buffer(buf : Any) -> Bytes raise JsError {
  from_any(try_sync(fn() { any(ffi_bytes_from_array_buffer(buf)) }))
}

///|
/// Copy a mutable `FixedArray[Byte]` into an immutable MoonBit `Bytes`.
pub fn bytes_from_fixed_array(arr : FixedArray[Byte]) -> Bytes {
  Bytes::from_array(arr[:])
}

///|
/// Copy an immutable MoonBit `Bytes` into a mutable `FixedArray[Byte]`.
pub fn bytes_to_fixed_array(bytes : Bytes) -> FixedArray[Byte] {
  FixedArray::makei(bytes.length(), fn(i) { bytes[i] })
}

///|
/// Concatenate an array of `Bytes` chunks into a single `Bytes`.
pub fn concat_bytes(chunks : Array[Bytes]) -> Bytes {
  let mut total = 0
  for c in chunks {
    total += c.length()
  }
  let out : Array[Byte] = Array(capacity=total)
  for c in chunks {
    for i in 0..<c.length() {
      out.push(c[i])
    }
  }
  Bytes::from_array(out[:])
}
