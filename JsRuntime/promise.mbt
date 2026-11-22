///|
/// JavaScript `Promise<T>`. Public typed APIs should be `async fn` and call
/// `wait()` internally so callers never see the Promise.
#external
pub type Promise[T]

///|
/// MoonBit builtin `%async.suspend`. Escape hatch; prefer `Promise::wait`
/// so rejection and cancellation go through `moonbitlang/async`.
pub async fn[T, E : Error] suspend(
  f : ((T) -> Unit, (E) -> Unit) -> Unit,
) -> T raise E = "%async.suspend"

///|
/// MoonBit builtin `%async.run`. Prefer `async fn main` / `async test` so
/// the official async event loop is running. Kept for `from_async` fallbacks.
pub fn run_async(f : async () -> Unit noraise) -> Unit = "%async.run"

///|
pub fn[T] Promise::to_any(self : Promise[T]) -> Any = "%identity"

///|
extern "js" fn ffi_promise_resolve(value : Any) -> Any =
  #| (value) => Promise.resolve(value)

///|
extern "js" fn ffi_promise_reject(error : Any) -> Any =
  #| (error) => Promise.reject(error)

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
fn[T] as_js_async_promise(p : Promise[T]) -> @js_async.Promise[T] {
  identity(p)
}

///|
fn jserror_from_async(err : Error) -> JsError {
  JsError::Thrown(message=err.to_string())
}

///|
/// Await a JavaScript Promise on the `moonbitlang/async` coroutine runtime.
/// Rejection becomes `raise JsError`. If `abort_controller` is a host
/// `AbortController`, MoonBit cancellation calls `.abort()` so `fetch` and
/// friends stop on the JS side too (`js_async.Promise.wait`).
pub async fn[T] Promise::wait(self : Promise[T], abort_controller? : Any) -> T raise JsError {
  let p = as_js_async_promise(self)
  try {
    match abort_controller {
      None => p.wait()
      Some(c) => {
        let ac : @js_async.AbortController = identity(c)
        p.wait(abort_controller=ac)
      }
    }
  } catch {
    e => raise jserror_from_async(e)
  }
}

///|
/// Run cancellable JS work: `make` receives a fresh `AbortSignal`. If this
/// MoonBit task is cancelled, the signal aborts. Use for `fetch` and other
/// APIs that honor `AbortSignal`.
pub async fn[T] run_js_promise(make : (Any) -> Promise[T]) -> T raise JsError {
  try {
    @js_async.run_promise(fn(sig) {
      let ours = make(identity(sig))
      as_js_async_promise(ours)
    })
  } catch {
    e => raise jserror_from_async(e)
  }
}

///|
/// Convert an async MoonBit function to a JavaScript Promise via
/// `moonbitlang/async/js_async` (exports to the host; no structured
/// concurrency on the JS side).
pub fn[A] from_async(f : async () -> A) -> Promise[A] noraise {
  identity(@js_async.Promise::from_async(f))
}

///|
extern "js" fn ffi_sleep(ms : Int) -> Promise[Unit] =
  #| (ms) => new Promise((resolve) => setTimeout(resolve, ms))

///|
/// Delay on the host event loop. Uses `setTimeout` (ECMA-429 global).
pub async fn sleep(ms : Int) -> Unit noraise {
  ffi_sleep(ms).wait() catch { _ => panic() }
}
