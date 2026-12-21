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
  Iter(fn() {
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
  Iter2(
    Iter(fn() {
      let r = ffi_iter_step(it)
      if is_undefined(r) {
        None
      } else {
        let pair = r.get("value")
        Some((pair.get_index(0).cast(), pair.get_index(1).cast()))
      }
    }),
  )
}

///|
extern "js" fn ffi_async_iter_next(obj : Any) -> Promise[Any] =
  #| (obj) => {
  #|   if (obj == null) return Promise.reject(new TypeError("not async iterable"));
  #|   let it = obj;
  #|   let map;
  #|   if (typeof it.next !== "function") {
  #|     map = (globalThis.__mbtAsyncIters ??= new WeakMap());
  #|     it = map.get(obj);
  #|     if (!it) {
  #|       if (typeof obj[Symbol.asyncIterator] !== "function") {
  #|         return Promise.reject(new TypeError("object is not async iterable"));
  #|       }
  #|       it = obj[Symbol.asyncIterator]();
  #|       map.set(obj, it);
  #|     }
  #|   }
  #|   return Promise.resolve(it.next()).then(
  #|     (r) => {
  #|       if (r && r.done) {
  #|         if (map) map.delete(obj);
  #|         return undefined;
  #|       }
  #|       return r;
  #|     },
  #|     (err) => {
  #|       if (map) map.delete(obj);
  #|       throw err;
  #|     },
  #|   );
  #| }

///|
/// Advance a JavaScript async iterable (`[Symbol.asyncIterator]`) or async
/// iterator by one step, returning `Some(value)` or `None` when done.
pub async fn async_iter_next(obj : Any) -> Any? raise JsError {
  let r = ffi_async_iter_next(obj).wait()
  if is_undefined(r) {
    None
  } else {
    Some(r.get("value"))
  }
}
