///|
/// JavaScript `Promise<T>`. Public typed APIs should be `async fn` and call
/// `wait()` internally so callers never see the Promise.
#external
pub type Promise[T]

///|
/// MoonBit builtin `%async.suspend`. Escape hatch; prefer `Promise::wait`
/// so rejection and cancellation go through `moonbitlang/core/async`.
pub async fn[T, E : Error] suspend(
  f : ((T) -> Unit, (E) -> Unit) -> Unit,
) -> T raise E = "%async.suspend"

///|
pub fn[T] Promise::to_any(self : Promise[T]) -> Any = "%identity"

///|
extern "js" fn ffi_promise_resolve(value : Any) -> Any =
  #| (value) => Promise.resolve(value)

///|
extern "js" fn ffi_promise_reject(error : Any) -> Any =
  #| (error) => Promise.reject(error)

///|
/// Invoke `f` inside `try_sync` and return its `Promise[T]` so synchronous
/// throws before Promise creation become `@JsRuntime.JsError`.
pub fn[T] try_promise(f : () -> Promise[T]) -> Promise[T] raise JsError {
  from_any(try_sync(fn() { f().to_any() }))
}

///|
/// `Promise.resolve(value)`.
pub fn[A] Promise::resolve(x : A) -> Promise[A] {
  ffi_promise_resolve(identity(x)) |> identity
}

///|
/// `Promise.reject(error)`.
pub fn Promise::reject(x : Any) -> Promise[Any] {
  ffi_promise_reject(x) |> identity
}

///|
extern "js" fn ffi_promise_with_resolvers() -> Any =
  #| () => Promise.withResolvers()

///|
/// `Promise.withResolvers()` — `{ promise, resolve, reject }`.
pub fn Promise::with_resolvers() -> Any {
  ffi_promise_with_resolvers()
}

///|
extern "js" fn ffi_promise_all(values : Any) -> Any =
  #| (values) => Promise.all(values)

///|
/// `Promise.all(iterable)`.
pub fn Promise::all(values : Any) -> Promise[Any] {
  ffi_promise_all(values) |> identity
}

///|
extern "js" fn ffi_promise_race(values : Any) -> Any =
  #| (values) => Promise.race(values)

///|
/// `Promise.race(iterable)`.
pub fn Promise::race(values : Any) -> Promise[Any] {
  ffi_promise_race(values) |> identity
}

///|
extern "js" fn ffi_promise_all_settled(values : Any) -> Any =
  #| (values) => Promise.allSettled(values)

///|
/// `Promise.allSettled(iterable)`.
pub fn Promise::all_settled(values : Any) -> Promise[Any] {
  ffi_promise_all_settled(values) |> identity
}

///|
extern "js" fn ffi_promise_any(values : Any) -> Any =
  #| (values) => Promise.any(values)

///|
/// `Promise.any(iterable)`.
pub fn Promise::any(values : Any) -> Promise[Any] {
  ffi_promise_any(values) |> identity
}

///|
extern "js" fn ffi_settle(p : Any) -> Any =
  #| (p) => Promise.resolve(p).then(
  #|   (value) => ({ ok: true, value: value }),
  #|   (error) => ({ ok: false, error: error }))

///|
/// Wrap `p` so it never rejects: the rejection value survives as data and
/// is classified by `JsError::from_js` (name, message, the value itself).
fn[T] settled(p : Promise[T]) -> @js_async.Promise[Any] {
  identity(ffi_settle(identity(p)))
}

///|
fn[T] unwrap_settled(r : Any) -> T raise JsError {
  let ok : Bool = r.get("ok").cast()
  if ok {
    r.get("value").cast()
  } else {
    raise JsError::from_js(r.get("error"))
  }
}

///|
/// Convert any error raised inside the async runtime into a `JsError`:
/// MoonBit task cancellation becomes `AbortError` (`is_cancelled()`).
pub fn JsError::from_error(err : Error) -> JsError {
  match err {
    Thrown(..) as e => e
    e => JsError::new("Error", e.to_string())
  }
}

///|
/// Await a JavaScript Promise on the `moonbitlang/core/async` coroutine runtime.
/// Rejection becomes `raise JsError` carrying the rejection value. If
/// `abort_controller` is a host `AbortController`, MoonBit cancellation calls
/// `.abort()` so `fetch` and friends stop on the JS side too, and the wait
/// raises `AbortError`.
pub async fn[T] Promise::wait(
  self : Promise[T],
  abort_controller? : Any,
) -> T raise JsError {
  let p = settled(self)
  let r = try {
    match abort_controller {
      None => p.wait()
      Some(c) => {
        let ac : @js_async.AbortController = identity(c)
        p.wait(abort_controller=ac)
      }
    }
  } catch {
    e => raise JsError::from_error(e)
  }
  unwrap_settled(r)
}

///|
/// Run cancellable JS work: `make` receives a fresh `AbortSignal`. If this
/// MoonBit task is cancelled, the signal aborts. Use for `fetch` and other
/// APIs that honor `AbortSignal`.
pub async fn[T] run_js_promise(make : (Any) -> Promise[T]) -> T raise JsError {
  let r = @js_async.run_promise(fn(sig) { settled(make(identity(sig))) }) catch {
    e => raise JsError::from_error(e)
  }
  unwrap_settled(r)
}

///|
/// Convert an async MoonBit function to a JavaScript Promise via
/// `moonbitlang/core/async/js_async` (exports to the host; no structured
/// concurrency on the JS side).
pub fn[A] from_async(f : async () -> A) -> Promise[A] noraise {
  identity(@js_async.Promise::from_async(f))
}
