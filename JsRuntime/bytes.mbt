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
extern "js" fn ffi_bytes_from_fixed_array(arr : FixedArray[Byte]) -> Bytes =
  #| (arr) => new Uint8Array(arr)

///|
/// Copy a mutable `FixedArray[Byte]` into an immutable MoonBit `Bytes`.
pub fn bytes_from_fixed_array(arr : FixedArray[Byte]) -> Bytes {
  ffi_bytes_from_fixed_array(arr)
}

///|
extern "js" fn ffi_bytes_to_fixed_array(bytes : Bytes) -> FixedArray[Byte] =
  #| (bytes) => new Uint8Array(bytes)

///|
/// Copy an immutable MoonBit `Bytes` into a mutable `FixedArray[Byte]`.
pub fn bytes_to_fixed_array(bytes : Bytes) -> FixedArray[Byte] {
  ffi_bytes_to_fixed_array(bytes)
}

///|
extern "js" fn ffi_new_text_encoder_opt() -> Any =
  #| () => (typeof TextEncoder === "function" ? new TextEncoder() : undefined)

///|
let shared_text_encoder : Any = ffi_new_text_encoder_opt()

///|
extern "js" fn ffi_bytes_from_chunk(chunk : Any, enc : Any) -> Bytes =
  #| (chunk, enc) => {
  #|   if (chunk instanceof Uint8Array) {
  #|     return new Uint8Array(chunk);
  #|   }
  #|   if (ArrayBuffer.isView(chunk)) {
  #|     return new Uint8Array(new Uint8Array(chunk.buffer, chunk.byteOffset, chunk.byteLength));
  #|   }
  #|   if (chunk instanceof ArrayBuffer || (typeof SharedArrayBuffer === "function" && chunk instanceof SharedArrayBuffer)) {
  #|     return new Uint8Array(new Uint8Array(chunk));
  #|   }
  #|   if (typeof chunk === "string") {
  #|     return (enc ? enc : new TextEncoder()).encode(chunk);
  #|   }
  #|   return new Uint8Array(0);
  #| }

///|
/// Safely convert a JS `Uint8Array`, `ArrayBufferView`, `ArrayBuffer`, or UTF-8
/// `String` chunk (e.g. from stream/socket callbacks) into an immutable `Bytes`.
pub fn bytes_from_chunk(chunk : Any) -> Bytes {
  ffi_bytes_from_chunk(chunk, shared_text_encoder)
}

///|
extern "js" fn ffi_blit_chunk_into_fixed_array(
  chunk : Any,
  dst : FixedArray[Byte],
  dst_offset : Int32,
  max_len : Int32,
) -> Any =
  #| (chunk, dst, dst_offset, max_len) => {
  #|   let view;
  #|   if (chunk instanceof Uint8Array) {
  #|     view = chunk;
  #|   } else if (ArrayBuffer.isView(chunk)) {
  #|     view = new Uint8Array(chunk.buffer, chunk.byteOffset, chunk.byteLength);
  #|   } else if (
  #|     chunk instanceof ArrayBuffer ||
  #|     (typeof SharedArrayBuffer === "function" && chunk instanceof SharedArrayBuffer)
  #|   ) {
  #|     view = new Uint8Array(chunk);
  #|   } else {
  #|     throw new TypeError("expected Uint8Array, ArrayBufferView, or ArrayBuffer");
  #|   }
  #|   const len = view.byteLength;
  #|   if (len === 0) return 0;
  #|   const avail = dst.length - dst_offset;
  #|   const limit = max_len < avail ? max_len : avail;
  #|   if (limit > 0) {
  #|     dst.set(len <= limit ? view : view.subarray(0, limit), dst_offset);
  #|   }
  #|   return len | 0;
  #| }

///|
/// Copy up to `max_len` bytes directly from a JS `Uint8Array`, `ArrayBufferView`,
/// or `ArrayBuffer` chunk into `dst` at `dst_offset` without an intermediate `Bytes`
/// allocation. Returns the total byte length of `chunk`.
pub fn blit_chunk_into_fixed_array(
  chunk : Any,
  dst : FixedArray[Byte],
  dst_offset : Int32,
  max_len : Int32,
) -> Int32 raise JsError {
  to_int32(
    try_sync(fn() {
      ffi_blit_chunk_into_fixed_array(chunk, dst, dst_offset, max_len)
    }),
  )
}

///|
extern "js" fn ffi_slice_chunk_tail(chunk : Any, start : Int32) -> Bytes =
  #| (chunk, start) => {
  #|   if (ArrayBuffer.isView(chunk)) {
  #|     const rem = chunk.byteLength - start;
  #|     return rem > 0 ? new Uint8Array(new Uint8Array(chunk.buffer, chunk.byteOffset + start, rem)) : new Uint8Array(0);
  #|   }
  #|   if (chunk instanceof ArrayBuffer || (typeof SharedArrayBuffer === "function" && chunk instanceof SharedArrayBuffer)) {
  #|     const rem = chunk.byteLength - start;
  #|     return rem > 0 ? new Uint8Array(new Uint8Array(chunk, start, rem)) : new Uint8Array(0);
  #|   }
  #|   return new Uint8Array(0);
  #| }

///|
/// Copy the tail `[start..]` of a JS binary chunk into an isolated immutable `Bytes`.
pub fn slice_chunk_tail(chunk : Any, start : Int32) -> Bytes {
  ffi_slice_chunk_tail(chunk, start)
}

///|
extern "js" fn ffi_text_encoder_encode_into_packed(
  enc : Any,
  source : String,
  destination : FixedArray[Byte],
) -> Any =
  #| (enc, source, destination) => {
  #|   const r = enc.encodeInto(source, destination);
  #|   return (BigInt(r.read >>> 0) << 32n) | BigInt(r.written >>> 0);
  #| }

///|
/// Call `TextEncoder.prototype.encodeInto(source, destination)` in a single FFI
/// crossing, returning `(read << 32) | written` packed into an `Int64`.
pub fn text_encoder_encode_into_packed(
  enc : Any,
  source : String,
  destination : FixedArray[Byte],
) -> Int64 raise JsError {
  num_to_i64_trunc(
    try_sync(fn() {
      ffi_text_encoder_encode_into_packed(enc, source, destination)
    }),
  )
}

///|
/// Create a new JS `WeakMap` (`Any`) for private per-object metadata without
/// mutating frozen or non-extensible host objects.
pub extern "js" fn weak_map_new() -> Any =
  #| () => new WeakMap()

///|
/// Read `map.get(key)` from a JS `WeakMap` (`undefined` if absent).
pub extern "js" fn weak_map_get(map : Any, key : Any) -> Any =
  #| (map, key) => map.get(key)

///|
/// Store `map.set(key, value)` in a JS `WeakMap`.
pub extern "js" fn weak_map_set(map : Any, key : Any, value : Any) -> Unit =
  #| (map, key, value) => { map.set(key, value); }

///|
/// Delete `map.delete(key)` from a JS `WeakMap`, returning whether an entry existed.
pub extern "js" fn weak_map_delete(map : Any, key : Any) -> Bool =
  #| (map, key) => map.delete(key)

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
