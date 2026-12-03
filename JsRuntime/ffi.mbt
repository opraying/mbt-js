///|
/// `obj[key]`. Runtime and generated code only — app packages go through
/// typed methods.
#alias("_[_]")
pub extern "js" fn Any::get(self : Any, key : String) -> Any =
  #| (obj, key) => obj[key]

///|
/// `obj[index]`.
pub extern "js" fn Any::get_index(self : Any, index : Int32) -> Any =
  #| (obj, index) => obj[index]

///|
/// `obj[index] = value`.
pub extern "js" fn Any::set_index(
  self : Any,
  index : Int32,
  value : Any,
) -> Unit =
  #| (obj, index, value) => { obj[index] = value; }

///|
/// `obj[key] = value`.
#alias("_[_]=_")
pub extern "js" fn Any::set(self : Any, key : String, value : Any) -> Unit =
  #| (obj, key, value) => { obj[key] = value }

///|
/// `obj[key](...args)`. `args` is `FixedArray` because `Array[T]` is
/// deprecated in `extern "js"` signatures (warning 0020).
pub extern "js" fn Any::call(
  self : Any,
  key : String,
  args : FixedArray[Any],
) -> Any =
  #| (obj, key, args) => obj[key](...args)

///|
/// `func(...args)`.
pub extern "js" fn Any::invoke(self : Any, args : FixedArray[Any]) -> Any =
  #| (func, args) => func(...args)

///|
/// `new cls(...args)`.
pub extern "js" fn js_new(cls : Any, args : FixedArray[Any]) -> Any =
  #| (cls, args) => new cls(...args)

///|
pub extern "js" fn global_this() -> Any =
  #| () => globalThis

///|
pub extern "js" fn undefined() -> Any =
  #| () => undefined

///|
pub extern "js" fn null() -> Any =
  #| () => null

///|
pub extern "js" fn is_object(v : Any) -> Bool =
  #| (v) => typeof v === "object" && v !== null

///|
pub extern "js" fn is_nullish(v : Any) -> Bool =
  #| (v) => v == null

///|
pub extern "js" fn is_null(v : Any) -> Bool =
  #| (v) => v === null

///|
pub extern "js" fn is_undefined(v : Any) -> Bool =
  #| (v) => v === undefined

///|
pub extern "js" fn is_array(v : Any) -> Bool =
  #| (v) => Array.isArray(v)

///|
pub extern "js" fn js_typeof(v : Any) -> String =
  #| (v) => typeof v

///|
pub extern "js" fn js_instanceof(v : Any, cls : Any) -> Bool =
  #| (v, cls) => v instanceof cls

///|
pub extern "js" fn js_equal(a : Any, b : Any) -> Bool =
  #| (a, b) => a === b

///|
pub impl Eq for Any with fn equal(self, other) {
  js_equal(self, other)
}

///|
pub extend Any with Eq::{equal, not_equal}

///|
/// Type-safe `instanceof`.
pub fn[T] TypeOf::is_instance(self : TypeOf[T], v : Any) -> Bool {
  js_instanceof(v, identity(self))
}

///|
/// `new cls(...args)` returning a typed handle.
pub fn[T] new_instance(cls : TypeOf[T], args : FixedArray[Any]) -> T {
  identity(js_new(identity(cls), args))
}

///|
/// Normalize a MoonBit `Int64` to a signed 64-bit JS `BigInt`.
/// MoonBit `--target js` passes negative `Int64` values in unsigned
/// two's-complement BigInt form; `BigInt.asIntN(64, x)` restores the sign.
pub extern "js" fn i64_to_js(x : Int64) -> Any =
  #| (x) => BigInt.asIntN(64, x)

///|
/// Normalize a MoonBit `UInt` to an unsigned 32-bit JS number (`>>> 0`).
/// MoonBit `--target js` stores `UInt` values >= 2^31 in signed int32 form.
pub extern "js" fn u32_to_js(x : UInt32) -> Any =
  #| (x) => x >>> 0

///|
/// Truncate a JS numeric value to a canonical 32-bit signed integer (`v | 0`).
pub extern "js" fn to_int32(v : Any) -> Int32 =
  #| (v) => v | 0

///|
/// Normalize a JS unsigned 32-bit number to MoonBit's internal `UInt`
/// representation (`v | 0`).
pub extern "js" fn to_u32(v : Any) -> UInt32 =
  #| (v) => v | 0

///|
/// Coerce a JS value to a canonical JS boolean (`Boolean(v)`).
pub extern "js" fn to_bool(v : Any) -> Bool =
  #| (v) => Boolean(v)

///|
/// Truncate a JS number (or BigInt) to a MoonBit `Int64`.
/// Non-finite / non-numeric inputs return `0L`.
pub extern "js" fn num_to_i64_trunc(v : Any) -> Int64 =
  #| (v) => {
  #|   if (typeof v === "bigint") return BigInt.asUintN(64, v);
  #|   const n = typeof v === "number" ? Math.trunc(v) : Math.trunc(Number(v));
  #|   return Number.isFinite(n) ? BigInt.asUintN(64, BigInt(n)) : 0n;
  #| }
