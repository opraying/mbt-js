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
extern "js" fn ffi_bytes_view_to_uint8_array(
  bytes : Bytes,
  off : Int32,
  len : Int32,
) -> Any =
  #| (bytes, off, len) => bytes.slice(off, off + len)

///|
/// Copy the slice `view` into a fresh, isolated JS `Uint8Array` (`Any`) so JS
/// mutations do not modify the underlying MoonBit `Bytes`.
pub fn bytes_view_to_uint8_array(view : BytesView) -> Any {
  ffi_bytes_view_to_uint8_array(view.data(), view.start_offset(), view.length())
}

///|
extern "js" fn ffi_bytes_view_as_readonly_uint8_array(
  bytes : Bytes,
  off : Int32,
  len : Int32,
) -> Any =
  #| (bytes, off, len) => bytes.subarray(off, off + len)

///|
/// Return an O(1) zero-copy JS `Uint8Array` view (`subarray`) over `view` for
/// read-only Web/Node APIs.
///
/// SAFETY: The returned `Uint8Array` aliases the underlying immutable MoonBit
/// `Bytes`; callers MUST NOT mutate the returned view or pass it to APIs that
/// write into it or detach its underlying buffer.
pub fn bytes_view_as_readonly_uint8_array(view : BytesView) -> Any {
  ffi_bytes_view_as_readonly_uint8_array(
    view.data(),
    view.start_offset(),
    view.length(),
  )
}

///|
extern "js" fn ffi_bytes_from_uint8_array(view : Any) -> Bytes =
  #| (view) => {
  #|   if (view instanceof Uint8Array) return view.slice();
  #|   if (ArrayBuffer.isView(view)) {
  #|     return new Uint8Array(view.buffer.slice(view.byteOffset, view.byteOffset + view.byteLength));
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
  #|     const copy = buf.slice(0);
  #|     return copy instanceof ArrayBuffer ? new Uint8Array(copy) : new Uint8Array(buf).slice();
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
  bytes.to_fixedarray()
}

///|
extern "js" fn ffi_bytes_from_chunk(chunk : Any) -> Bytes =
  #| (chunk) => {
  #|   if (chunk instanceof Uint8Array) {
  #|     return new Uint8Array(chunk.buffer, chunk.byteOffset, chunk.byteLength).slice();
  #|   }
  #|   if (ArrayBuffer.isView(chunk)) {
  #|     return new Uint8Array(chunk.buffer, chunk.byteOffset, chunk.byteLength).slice();
  #|   }
  #|   if (chunk instanceof ArrayBuffer || (typeof SharedArrayBuffer === "function" && chunk instanceof SharedArrayBuffer)) {
  #|     return new Uint8Array(chunk).slice();
  #|   }
  #|   if (typeof chunk === "string") {
  #|     return new TextEncoder().encode(chunk);
  #|   }
  #|   return new Uint8Array(0);
  #| }

///|
/// Safely convert a JS `Uint8Array`, `ArrayBufferView`, `ArrayBuffer`, or UTF-8
/// `String` chunk (e.g. from stream/socket callbacks) into an immutable `Bytes`.
pub fn bytes_from_chunk(chunk : Any) -> Bytes {
  ffi_bytes_from_chunk(chunk)
}

///|
extern "js" fn ffi_concat_bytes(
  chunks : FixedArray[Bytes],
  total : Int32,
) -> Bytes =
  #| (chunks, total) => {
  #|   const out = new Uint8Array(total);
  #|   let pos = 0;
  #|   for (let i = 0; i < chunks.length; i++) {
  #|     const c = chunks[i];
  #|     out.set(c, pos);
  #|     pos += c.length;
  #|   }
  #|   return out;
  #| }

///|
/// Concatenate an array of `Bytes` chunks into a single `Bytes`.
pub fn concat_bytes(chunks : Array[Bytes]) -> Bytes {
  if chunks.length() == 0 {
    return b""
  }
  if chunks.length() == 1 {
    return chunks[0]
  }
  let mut total = 0
  for c in chunks {
    total += c.length()
  }
  if total == 0 {
    return b""
  }
  ffi_concat_bytes(FixedArray::from_array(chunks[:]), total)
}
