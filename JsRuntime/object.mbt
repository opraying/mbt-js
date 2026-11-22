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
pub extern "js" fn json_stringify(value : Any) -> String =
  #| (value) => JSON.stringify(value)

///|
pub extern "js" fn json_stringify_pretty(value : Any, space : Int) -> String =
  #| (value, space) => JSON.stringify(value, null, space)

///|
pub extern "js" fn json_parse(text : String) -> Any =
  #| (text) => JSON.parse(text)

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
