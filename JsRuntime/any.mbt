///|
/// Opaque JavaScript value. Zero-cost at the JS backend: `%identity` is
/// erased. Casts are the caller's contract, like TypeScript `as`.
#external
pub type Any

///|
/// JavaScript constructor / class object. Analogous to TypeScript
/// `typeof ClassName`.
#external
pub type TypeOf[T]

///|
/// Unsound, zero-cost bit-cast. Prefer `any` / `Any::cast` at call sites.
pub fn[A, B] identity(value : A) -> B = "%identity"

///|
/// Box any MoonBit value as a JavaScript value.
pub fn[T] any(value : T) -> Any = "%identity"

///|
/// Unbox a JavaScript value. Wrong casts are a programming error and surface
/// as a JavaScript TypeError (or worse) at runtime.
pub fn[T] Any::cast(self : Any) -> T = "%identity"

///|
/// View an opaque JS handle as `Any`. Generated types expose this as a method
/// on the handle; this free function is for the runtime and the translator.
pub fn[T] as_any(value : T) -> Any = "%identity"

///|
/// Opposite of `as_any`.
pub fn[T] from_any(value : Any) -> T = "%identity"

///|
/// `None` becomes JavaScript `undefined` (MoonBit `Option` erases this way
/// on the JS backend). Use `from_option` when the host wants `null`.
pub fn[T] nullable(opt : T?) -> Any = "%identity"

///|
pub fn[T] TypeOf::as_any(self : TypeOf[T]) -> Any = "%identity"

///|
/// Values viewable as an untyped JavaScript `@JsRuntime.Any`. Every generated
/// interface type and `Any` itself implement this trait, enabling polymorphic
/// `T::cast` and generic helpers.
pub(open) trait JsValue {
  fn as_any(Self) -> Any
}

///|
pub fn Any::as_any(self : Any) -> Any = "%identity"

///|
pub impl JsValue for Any with fn as_any(self : Any) -> Any {
  self
}

///|
/// Execute `f(value)` for its side effects and return `value`, enabling
/// fluent pipelines (`x |> @JsRuntime.tap(fn(v) { ... })`).
pub fn[T] tap(value : T, f : (T) -> Unit raise?) -> T raise? {
  f(value)
  value
}

///|
/// Execute `f(self)` for its side effects and return `self`, enabling
/// fluent method chaining on `@JsRuntime.Any`.
pub fn Any::tap(self : Any, f : (Any) -> Unit raise?) -> Any raise? {
  f(self)
  self
}
