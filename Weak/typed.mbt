///|
/// - **Overlay**: stdlib-traits
/// A typed JavaScript `WeakRef` (API_CONSISTENCY.md D3/S11): holds `T`
/// without keeping it alive. `T` must be an object on the JS side (a MoonBit
/// struct, enum payload, closure or any `#external` handle); primitives make
/// `new` raise `TypeError`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/WeakRef
#external
pub type WeakRef[T]

///|
/// `new WeakRef(target)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/WeakRef/WeakRef
pub fn[T] WeakRef::new(target : T) -> WeakRef[T] raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      @JsRuntime.js_new(@JsRuntime.global_this()["WeakRef"], [
        @JsRuntime.any(target),
      ])
    }),
  )
}

///|
/// The target, or `None` once it has been garbage-collected (`deref()`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/WeakRef/deref
pub fn[T] WeakRef::get(self : WeakRef[T]) -> T? {
  @JsRuntime.identity_option(@JsRuntime.as_any(self).call("deref", []))
}

///|
/// View as an untyped `@JsRuntime.Any`.
pub fn[T] WeakRef::as_any(self : WeakRef[T]) -> @JsRuntime.Any = "%identity"
