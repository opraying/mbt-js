///|
/// Wrap a 0-argument MoonBit function as a JavaScript function. Zero-cost.
pub fn[A] from_fn0(f : () -> A) -> Any = "%identity"

///|
pub fn[A, B] from_fn1(f : (A) -> B) -> Any = "%identity"

///|
pub fn[A, B, C] from_fn2(f : (A, B) -> C) -> Any = "%identity"

///|
pub fn[A, B, C, D] from_fn3(f : (A, B, C) -> D) -> Any = "%identity"

///|
pub fn[A, B, C, D, E] from_fn4(f : (A, B, C, D) -> E) -> Any = "%identity"

///|
pub fn[A, B, C, D, E, F] from_fn5(f : (A, B, C, D, E) -> F) -> Any = "%identity"

///|
extern "js" fn ffi_from_fn_rest(f : (FixedArray[Any]) -> Unit) -> Any =
  #| (f) => (...args) => f(args)

///|
/// Wrap a MoonBit function as a variadic JavaScript function: the host's
/// arguments arrive as one array (`(...args) => f(args)`).
pub fn from_fn_rest(f : (Array[Any]) -> Unit) -> Any {
  ffi_from_fn_rest(fn(xs) { f(Array::from_fixed_array(xs)) })
}
