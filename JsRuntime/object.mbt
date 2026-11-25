///|
pub extern "js" fn new_object() -> Any =
  #| () => ({})

///|
pub extern "js" fn new_array() -> Any =
  #| () => []

///|
extern "js" fn ffi_object_keys(obj : Any) -> FixedArray[String] =
  #| (obj) => Object.keys(obj)

///|
/// Return `Object.keys(obj)` directly as a `FixedArray[String]` without
/// allocating an extra MoonBit `Array` wrapper.
pub fn object_keys_fixed(obj : Any) -> FixedArray[String] {
  ffi_object_keys(obj)
}

///|
/// Return `Object.keys(obj)` as a MoonBit `Array[String]`.
pub fn object_keys(obj : Any) -> Array[String] {
  Array::from_fixed_array(ffi_object_keys(obj))
}

///|
extern "js" fn ffi_object_values(obj : Any) -> FixedArray[Any] =
  #| (obj) => Object.values(obj)

///|
/// Return `Object.values(obj)` directly as a `FixedArray[Any]` without
/// allocating an extra MoonBit `Array` wrapper.
pub fn object_values_fixed(obj : Any) -> FixedArray[Any] {
  ffi_object_values(obj)
}

///|
/// Return `Object.values(obj)` as a MoonBit `Array[Any]`.
pub fn object_values(obj : Any) -> Array[Any] {
  Array::from_fixed_array(ffi_object_values(obj))
}

///|
pub extern "js" fn object_assign(target : Any, source : Any) -> Any =
  #| (target, source) => Object.assign(target, source)

///|
pub extern "js" fn object_has_own(obj : Any, key : String) -> Bool =
  #| (obj, key) => Object.hasOwn(obj, key)

///|
/// Set an own enumerable property on `obj`, guarding `"__proto__"` via
/// `Object.defineProperty` so prototype pollution cannot occur.
/// No-op when `obj` is `null` or `undefined`.
pub extern "js" fn set_prop_safe(
  obj : Any,
  key : String,
  value : Any,
) -> Unit =
  #| (obj, key, value) => {
  #|   if (obj == null) return;
  #|   if (key === "__proto__") {
  #|     Object.defineProperty(obj, key, { value, writable: true, enumerable: true, configurable: true });
  #|   } else {
  #|     obj[key] = value;
  #|   }
  #| }

///|
/// Method alias for `set_prop_safe`.
pub fn Any::set_prop_safe(self : Any, key : String, value : Any) -> Unit {
  set_prop_safe(self, key, value)
}

///|
/// Build a plain JS object from `(key, value)` pairs without intermediate
/// tuple-array copies and guarding `"__proto__"` via `set_prop_safe`.
pub fn from_entries(entries : ArrayView[(String, Any)]) -> Any {
  let obj = new_object()
  for pair in entries {
    set_prop_safe(obj, pair.0, pair.1)
  }
  obj
}

///|
extern "js" fn ffi_json_stringify(value : Any) -> Any =
  #| (value) => JSON.stringify(value)

///|
extern "js" fn ffi_json_stringify_pretty(value : Any, space : Int) -> Any =
  #| (value, space) => JSON.stringify(value, null, space)

///|
extern "js" fn ffi_json_parse(text : String) -> Any =
  #| (text) => JSON.parse(text)

///|
/// `JSON.stringify(value)`. Host throws (circular objects, BigInt) become
/// `raise JsError`; `undefined` returns `""`.
pub fn json_stringify(value : Any) -> String raise JsError {
  let res = try_sync(fn() { ffi_json_stringify(value) })
  if is_undefined(res) {
    ""
  } else {
    res.cast()
  }
}

///|
/// `JSON.stringify(value, null, space)`.
pub fn json_stringify_pretty(value : Any, space : Int) -> String raise JsError {
  let res = try_sync(fn() { ffi_json_stringify_pretty(value, space) })
  if is_undefined(res) {
    ""
  } else {
    res.cast()
  }
}

///|
/// `JSON.parse(text)`. Invalid JSON raises `JsError` (`SyntaxError`).
pub fn json_parse(text : String) -> Any raise JsError {
  try_sync(fn() { ffi_json_parse(text) })
}

///|
pub extern "js" fn Any::to_string(self : Any) -> String =
  #| (self) => self == null ? String(self) : self.toString()

///|
pub impl Show for Any with output(self, logger) {
  logger.write_string(self.to_string())
}

///|
pub extend Any with Show::{output}

///|
pub impl @debug.Debug for Any with to_repr(self) {
  @debug.Repr::literal(self.to_string())
}

///|
pub extend Any with @debug.Debug::{to_repr}

///|
pub extern "js" fn log(message : Any) -> Unit =
  #| (message) => { console.log(message); }

///|
/// Safe property read (`undefined` when `self` is `null` or `undefined`).
pub extern "js" fn Any::get_prop(self : Any, key : String) -> Any =
  #| (self, key) => (self == null ? undefined : self[key])

///|
/// Safe property write (no-op when `self` is `null` or `undefined`; guards
/// `"__proto__"` via `Object.defineProperty`).
pub fn Any::set_prop(
  self : Any,
  key : String,
  value : Any,
) -> Unit {
  set_prop_safe(self, key, value)
}

///|
/// Property existence check (`key in self`), returning `false` for primitives
/// and nullish values.
pub extern "js" fn Any::has_prop(self : Any, key : String) -> Bool =
  #| (self, key) => self != null && (typeof self === "object" || typeof self === "function") && (key in self)

///|
/// Delete a property (`delete self[key]`), returning `false` for primitives
/// and nullish values.
pub extern "js" fn Any::delete_prop(self : Any, key : String) -> Bool =
  #| (self, key) => (self != null && (typeof self === "object" || typeof self === "function") ? delete self[key] : false)

///|
/// Call `self[name](...args)`, converting host throws into `JsError`.
pub fn Any::call_method(
  self : Any,
  name : String,
  args : Array[Any],
) -> Any raise JsError {
  let fixed = FixedArray::from_array(args[:])
  try_sync(fn() { self.call(name, fixed) })
}
