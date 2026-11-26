///|
/// - **Overlay**: builder-values
/// Mutable JS buffer views accepted by `@BunFfi.ptr`.
/// Immutable MoonBit `Bytes` is intentionally excluded so native C calls
/// cannot mutate immutable `Bytes` storage.
/// Docs: https://bun.sh/docs/api/ffi#pointers
pub(open) trait ToFfiBuffer {
  fn to_ffi_buffer_any(Self) -> @JsRuntime.Any
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.ArrayBuffer with fn to_ffi_buffer_any(
  self : @ArrayBuffer.ArrayBuffer,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.SharedArrayBuffer with fn to_ffi_buffer_any(
  self : @ArrayBuffer.SharedArrayBuffer,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.DataView with fn to_ffi_buffer_any(
  self : @ArrayBuffer.DataView,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Int8Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Int8Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Uint8ClampedArray with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Uint8ClampedArray,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Int16Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Int16Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Uint16Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Uint16Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Int32Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Int32Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Uint32Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Uint32Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Float32Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Float32Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.Float64Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.Float64Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.BigInt64Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.BigInt64Array,
) {
  self.as_any()
}

///|
pub impl ToFfiBuffer for @ArrayBuffer.BigUint64Array with fn to_ffi_buffer_any(
  self : @ArrayBuffer.BigUint64Array,
) {
  self.as_any()
}

///|
/// Return the native memory pointer address for a mutable JS buffer/view (`bun:ffi` `ptr`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/ffi#pointers
pub fn[B : ToFfiBuffer] ptr(
  buffer : B,
  byte_offset? : Double,
) -> Double raise @JsRuntime.JsError {
  require_available()
  let m = @JsRuntime.builtin_module("bun:ffi").unwrap()
  match byte_offset {
    Some(off) =>
      m
      .call_method("ptr", [buffer.to_ffi_buffer_any(), @JsRuntime.any(off)])
      .cast()
    None => m.call_method("ptr", [buffer.to_ffi_buffer_any()]).cast()
  }
}

///|
/// Escape hatch for mutable Node `Buffer` / typed views held as `@JsRuntime.Any`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/ffi#pointers
pub fn ptr_raw(
  buffer : @JsRuntime.Any,
  byte_offset? : Double,
) -> Double raise @JsRuntime.JsError {
  require_available()
  let m = @JsRuntime.builtin_module("bun:ffi").unwrap()
  match byte_offset {
    Some(off) => m.call_method("ptr", [buffer, @JsRuntime.any(off)]).cast()
    None => m.call_method("ptr", [buffer]).cast()
  }
}
