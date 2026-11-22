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
pub fn object_keys(obj : Any) -> Array[String] {
  Array::from_fixed_array(ffi_object_keys(obj))
}

///|
extern "js" fn ffi_object_values(obj : Any) -> FixedArray[Any] =
  #| (obj) => Object.values(obj)

///|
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
extern "js" fn ffi_from_entries(entries : FixedArray[(String, Any)]) -> Any =
  #| (entries) => Object.fromEntries(entries.map(e => [e._0, e._1]))

///|
pub fn from_entries(entries : Array[(String, Any)]) -> Any {
  ffi_from_entries(FixedArray::from_array(entries[:]))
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
/// Safe property write (no-op when `self` is `null` or `undefined`).
pub extern "js" fn Any::set_prop(
  self : Any,
  key : String,
  value : Any,
) -> Unit =
  #| (self, key, value) => {
  #|   if (self != null) {
  #|     self[key] = value;
  #|   }
  #| }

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
