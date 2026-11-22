///|
/// Wrap a 0-argument MoonBit function as a JavaScript function. Zero-cost.
pub fn[A] from_fn0(f : () -> A) -> Any = "%identity"

///|
pub fn[A, B] from_fn1(f : (A) -> B) -> Any = "%identity"

///|
pub fn[A, B, C] from_fn2(f : (A, B) -> C) -> Any = "%identity"

///|
pub fn[A, B, C, D] from_fn3(f : (A, B, C) -> D) -> Any = "%identity"
