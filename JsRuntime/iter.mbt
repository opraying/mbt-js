///|
extern "js" fn ffi_iterator(iterable : Any) -> Any =
  #| (it) => it[Symbol.iterator]()

///|
extern "js" fn ffi_iter_step(iterator : Any) -> Any =
  #| (it) => { const r = it.next(); return r.done ? undefined : r; }

///|
/// Lazily iterate a JavaScript iterable (`for…of` order). Used by generated
/// `iter()` on setlike / `iterable<V>` interfaces.
pub fn[T] iter_of(iterable : Any) -> Iter[T] {
  let it = ffi_iterator(iterable)
  Iter::new(fn() {
    let r = ffi_iter_step(it)
    if is_undefined(r) {
      None
    } else {
      Some(r.get("value").cast())
    }
  })
}

///|
/// Lazily iterate a JavaScript iterable of `[key, value]` pairs (`Map`,
/// `Headers`, `URLSearchParams`, …). Used by generated `iter2()`.
pub fn[K, V] iter2_of(iterable : Any) -> Iter2[K, V] {
  let it = ffi_iterator(iterable)
  Iter2::new(fn() {
    let r = ffi_iter_step(it)
    if is_undefined(r) {
      None
    } else {
      let pair = r.get("value")
      Some((pair.get_index(0).cast(), pair.get_index(1).cast()))
    }
  })
}
