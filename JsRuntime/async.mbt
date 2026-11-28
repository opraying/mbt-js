///|
/// Async kit (API_CONSISTENCY.md D7): the same names as every other
/// `<P>Runtime`, wrapping `moonbitlang/core/async` so apps never import it
/// directly. The scheduler is the host event loop.

///|
/// Start `main` as a root task on the host event loop and return at once
/// (JS has no blocking main loop). An error escaping `main` is reported with
/// `console.error` and sets `process.exitCode = 1` where it exists. Inside
/// `async fn main` / `async test` just call async functions directly.
pub fn run_async(main : async () -> Unit) -> Unit {
  @async.run_async_main(async fn() {
    main() catch {
      e => report_uncaught(JsError::from_error(e))
    }
  })
}

///|
extern "js" fn ffi_report_uncaught(text : String, value : Any) -> Unit =
  #| (text, value) => {
  #|   console.error("uncaught error in run_async: " + text);
  #|   if (typeof process === "object" && process) process.exitCode = 1;
  #| }

///|
fn report_uncaught(e : JsError) -> Unit {
  ffi_report_uncaught(e.to_string(), e.value())
}

///|
/// Suspend the current task for `ms` milliseconds (a host timer). A
/// cancelled task resumes early.
pub async fn sleep_ms(ms : Int32) -> Unit noraise {
  @async.sleep(ms)
}

///|
/// Let other ready tasks run before continuing.
pub async fn yield_now() -> Unit noraise {
  @async.pause()
}

///|
/// Run `f` with a deadline: `Some(result)`, or `None` after `ms`
/// milliseconds (then `f` is cancelled, which aborts the host operation it
/// awaits). Errors raised by `f` propagate as `JsError` (`JsError::from_error`).
pub async fn[X] with_timeout_ms(
  ms : Int32,
  f : async () -> X,
) -> X? raise JsError {
  @async.with_timeout_opt(ms, async fn() { propagate_cancel(f) }) catch {
    e => raise JsError::from_error(e)
  }
}

///|
/// Run `f` with a deadline of `ms` milliseconds. On timeout `f` is cancelled
/// and a `JsError` named `TimeoutError` (`is_timeout()`) is raised; any other
/// error is converted with `JsError::from_error`.
pub async fn[X] with_timeout(ms : Int32, f : async () -> X) -> X raise JsError {
  @async.with_timeout(
    ms,
    async fn() { propagate_cancel(f) },
    error=JsError::new("TimeoutError", "operation timed out after \{ms} ms"),
  ) catch {
    e => raise JsError::from_error(e)
  }
}

///|
/// Run every thunk concurrently and collect the results in order; the first
/// failure cancels the rest.
pub async fn[X] all_async(
  fs : ArrayView[async () -> X],
  max_concurrent? : Int32,
) -> Array[X] {
  @async.all(
    fs.map(fn(f) { async fn() { propagate_cancel(f) } }),
    max_concurrency?=max_concurrent,
  )
}

///|
/// Run the thunks concurrently and return the first result; the rest are
/// cancelled. `allow_failure=true` waits for the first success.
pub async fn[X] any_async(
  fs : ArrayView[async () -> X],
  max_concurrent? : Int32,
  allow_failure? : Bool,
) -> X {
  @async.any(
    fs.map(fn(f) { async fn() { propagate_cancel(f) } }),
    max_concurrency?=max_concurrent,
    allow_failure?,
  )
}

///|
/// Generated host calls report a cancelled task as `JsError` `AbortError`
/// (D7: cancellation is visible through `is_cancelled()`), and `sleep_ms` /
/// `yield_now` are `noraise`. The structured-concurrency kit above needs the
/// runtime's own cancellation signal, so each child thunk is wrapped: once
/// the task is being cancelled, any outcome is turned back into the
/// `moonbitlang/core/async` cancellation (`pause()` raises it immediately).
async fn[X] propagate_cancel(f : async () -> X) -> X {
  let r : Result[X, Error] = Ok(f()) catch { e => Err(e) }
  if @async.is_being_cancelled() {
    @async.pause()
  }
  match r {
    Ok(v) => v
    Err(e) => raise e
  }
}

///|
/// Bounded or unbounded cooperative MPMC async queue backed by `moonbitlang/core/async`.
pub struct AsyncQueue[X] {
  priv inner : @async.Queue[X]
}

///|
pub fn[X] AsyncQueue::unbounded() -> AsyncQueue[X] {
  { inner: @async.Queue(kind=Unbounded), }
}

///|
pub fn[X] AsyncQueue::bounded(capacity : Int32) -> AsyncQueue[X] {
  { inner: @async.Queue(kind=Blocking(capacity)), }
}

///|
pub fn[X] AsyncQueue::discard_oldest(capacity : Int32) -> AsyncQueue[X] {
  { inner: @async.Queue(kind=DiscardOldest(capacity)), }
}

///|
pub fn[X] AsyncQueue::discard_latest(capacity : Int32) -> AsyncQueue[X] {
  { inner: @async.Queue(kind=DiscardLatest(capacity)), }
}

///|
pub async fn[X] AsyncQueue::put(self : AsyncQueue[X], item : X) -> Unit {
  self.inner.put(item)
}

///|
pub fn[X] AsyncQueue::try_put(self : AsyncQueue[X], item : X) -> Bool raise {
  self.inner.try_put(item)
}

///|
pub async fn[X] AsyncQueue::get(self : AsyncQueue[X]) -> X {
  self.inner.get()
}

///|
pub fn[X] AsyncQueue::try_get(self : AsyncQueue[X]) -> X? raise {
  self.inner.try_get()
}

///|
pub fn[X] AsyncQueue::close(
  self : AsyncQueue[X],
  clear~ : Bool = false,
) -> Unit {
  self.inner.close(clear~)
}

///|
/// Handle to a task spawned in an `AsyncScope`.
pub struct AsyncTask[X] {
  priv inner : @async.Task[X]
}

///|
pub async fn[X] AsyncTask::wait(self : AsyncTask[X]) -> X {
  self.inner.wait()
}

///|
pub fn[X] AsyncTask::try_wait(self : AsyncTask[X]) -> X? raise {
  self.inner.try_wait()
}

///|
pub fn[X] AsyncTask::cancel(self : AsyncTask[X]) -> Unit {
  self.inner.cancel()
}

///|
/// Structured-concurrency task scope wrapping `@async.TaskGroup`, usable from
/// generated or app packages without importing `moonbitlang/core/async` directly.
pub struct AsyncScope {
  priv inner : @async.TaskGroup
}

///|
#callsite(autofill(loc))
pub fn[X] AsyncScope::spawn(
  self : AsyncScope,
  f : async () -> X,
  no_wait~ : Bool = false,
  allow_failure~ : Bool = false,
  loc~ : SourceLoc,
) -> AsyncTask[X] {
  { inner: self.inner.spawn(f, no_wait~, allow_failure~, loc~), }
}

///|
#callsite(autofill(loc))
pub fn AsyncScope::spawn_bg(
  self : AsyncScope,
  f : async () -> Unit,
  no_wait~ : Bool = true,
  allow_failure~ : Bool = false,
  loc~ : SourceLoc,
) -> Unit {
  self.inner.spawn_bg(f, no_wait~, allow_failure~, loc~)
}

///|
pub fn AsyncScope::add_defer(
  self : AsyncScope,
  f : async () -> Unit nocancel,
) -> Unit {
  self.inner.add_defer(f)
}

///|
pub async fn AsyncScope::return_immediately(self : AsyncScope) -> Unit {
  self.inner.return_immediately()
}

///|
/// Execute `f` inside a structured `AsyncScope`, waiting for child tasks before returning.
pub async fn with_async_scope(f : async (AsyncScope) -> Unit) -> Unit {
  @async.with_task_group(async fn(tg) { f({ inner: tg, }) })
}
