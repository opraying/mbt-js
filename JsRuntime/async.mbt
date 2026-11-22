///|
/// Async kit (API_CONSISTENCY.md D7): the same names as every other
/// `<P>Runtime`, wrapping `moonbitlang/async` so apps never import it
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
pub async fn sleep_ms(ms : Int) -> Unit noraise {
  @async.sleep(ms) catch {
    _ => ()
  }
}

///|
/// Let other ready tasks run before continuing.
pub async fn yield_now() -> Unit noraise {
  @async.pause() catch {
    _ => ()
  }
}

///|
/// Run `f` with a deadline: `Some(result)`, or `None` after `ms`
/// milliseconds (then `f` is cancelled, which aborts the host operation it
/// awaits). Errors raised by `f` propagate as `JsError` (`JsError::from_error`).
pub async fn[X] with_timeout_ms(ms : Int, f : async () -> X) -> X? raise JsError {
  @async.with_timeout_opt(ms, async fn() { propagate_cancel(f) }) catch {
    e => raise JsError::from_error(e)
  }
}

///|
/// Run `f` with a deadline of `ms` milliseconds. On timeout `f` is cancelled
/// and a `JsError` named `TimeoutError` (`is_timeout()`) is raised; any other
/// error is converted with `JsError::from_error`.
pub async fn[X] with_timeout(ms : Int, f : async () -> X) -> X raise JsError {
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
  max_concurrent? : Int,
) -> Array[X] {
  @async.all(fs.map(fn(f) { async fn() { propagate_cancel(f) } }), max_concurrent?)
}

///|
/// Run the thunks concurrently and return the first result; the rest are
/// cancelled. `allow_failure=true` waits for the first success.
pub async fn[X] any_async(
  fs : ArrayView[async () -> X],
  max_concurrent? : Int,
  allow_failure? : Bool,
) -> X {
  @async.any(
    fs.map(fn(f) { async fn() { propagate_cancel(f) } }),
    max_concurrent?,
    allow_failure?,
  )
}
///|
/// Generated host calls report a cancelled task as `JsError` `AbortError`
/// (D7: cancellation is visible through `is_cancelled()`), and `sleep_ms` /
/// `yield_now` are `noraise`. The structured-concurrency kit above needs the
/// runtime's own cancellation signal, so each child thunk is wrapped: once
/// the task is being cancelled, any outcome is turned back into the
/// `moonbitlang/async` cancellation (`pause()` raises it immediately).
async fn[X] propagate_cancel(f : async () -> X) -> X {
  let r : Result[X, Error] = try Ok(f()) catch { e => Err(e) }
  if @async.is_being_cancelled() {
    @async.pause()
  }
  match r {
    Ok(v) => v
    Err(e) => raise e
  }
}