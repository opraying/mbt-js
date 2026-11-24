///|
/// JavaScript `null | T`. Use this on struct fields. MoonBit `T?` is
/// `undefined | T` on the JS backend; a JS `null` inside `T?` becomes
/// `Some(null)` and then blows up on use.
#external
pub type Nullable[T]

///|
/// JavaScript `null | undefined | T`.
#external
pub type Nullish[T]

///|
pub fn[T] Nullable::to_option(self : Nullable[T]) -> T? {
  if is_null(self |> any) {
    None
  } else {
    Some(self |> identity)
  }
}

///|
pub fn[T] Nullable::is_null(self : Nullable[T]) -> Bool {
  is_null(self |> any)
}

///|
pub fn[T] Nullish::to_option(self : Nullish[T]) -> T? {
  if is_nullish(self |> any) {
    None
  } else {
    Some(self |> identity)
  }
}

///|
pub fn[T] Nullish::is_nullish(self : Nullish[T]) -> Bool {
  is_nullish(self |> any)
}

///|
/// Convert a JavaScript value to `T?`, mapping `null` and `undefined` to
/// `None`. The safe way to read a missing property.
pub fn[T] identity_option(v : Any) -> T? {
  if is_nullish(v) {
    None
  } else {
    Some(identity(v))
  }
}

///|
/// `Some(v)` → `v`, `None` → JavaScript `null`.
pub fn[A] from_option(opt : A?) -> Any {
  match opt {
    Some(v) => identity(v)
    None => null()
  }
}

///|
/// `Some(v)` → `v`, `None` → JavaScript `undefined`.
/// Safe for all option types (including sentinel `Bool?` and boxed `Double?` /
/// `#external?`) because the `match` runs in MoonBit before crossing FFI.
pub fn[A] from_option_undef(opt : A?) -> Any {
  match opt {
    Some(v) => identity(v)
    None => undefined()
  }
}
