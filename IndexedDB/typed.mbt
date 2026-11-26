///|
/// - **Overlay**: raii-async
/// Await an `IDBRequest` until `success` or `error` fires.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/IDBRequest
pub async fn IDBRequest::wait(
  self : IDBRequest,
) -> @JsRuntime.Any raise @JsRuntime.JsError {
  if self.ready_state() == "done" {
    match self.error() {
      Some(err) => raise @JsRuntime.JsError::from_js(err)
      None => return self.result()
    }
  }
  let bag = @JsRuntime.Promise::with_resolvers()
  self.set_onsuccess(
    @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
      ignore(bag["resolve"].invoke([self.result()]))
    }),
  )
  self.set_onerror(
    @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
      let err = match self.error() {
        Some(e) => e
        None => @JsRuntime.any("IDBRequest failed")
      }
      ignore(bag["reject"].invoke([err]))
    }),
  )
  let p : @JsRuntime.Promise[@JsRuntime.Any] = bag["promise"].cast()
  p.wait()
}

///|
/// Open an IndexedDB database asynchronously, optionally handling
/// `upgradeneeded` with `(db, old_version, new_version)`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/IDBFactory/open
pub async fn open_async(
  name : String,
  version? : Int32,
  on_upgrade? : (IDBDatabase, Int32, Int32) -> Unit,
) -> IDBDatabase raise @JsRuntime.JsError {
  let req = open(name, version?)
  let bag = @JsRuntime.Promise::with_resolvers()
  if on_upgrade is Some(cb) {
    req.set_onupgradeneeded(
      @JsRuntime.from_fn1(fn(ev : @JsRuntime.Any) {
        let db : IDBDatabase = req.result().cast()
        let old_v : Int32 = match @JsRuntime.identity_option(ev["oldVersion"]) {
          Some(v) => v
          None => 0
        }
        let new_v : Int32 = match @JsRuntime.identity_option(ev["newVersion"]) {
          Some(v) => v
          None => 0
        }
        cb(db, old_v, new_v)
      }),
    )
  }
  req.set_onsuccess(
    @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
      ignore(bag["resolve"].invoke([req.result()]))
    }),
  )
  req.set_onerror(
    @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
      let err = match req.error() {
        Some(e) => e
        None => @JsRuntime.any("IDBOpenDBRequest failed")
      }
      ignore(bag["reject"].invoke([err]))
    }),
  )
  let p : @JsRuntime.Promise[IDBDatabase] = bag["promise"].cast()
  p.wait()
}

///|
/// Await an `IDBTransaction` until `complete`, `error`, or `abort` fires.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/IDBTransaction
pub async fn IDBTransaction::wait_complete(
  self : IDBTransaction,
) -> Unit raise @JsRuntime.JsError {
  let bag = @JsRuntime.Promise::with_resolvers()
  let raw = self.as_any()
  raw["oncomplete"] = @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
    ignore(bag["resolve"].invoke([@JsRuntime.undefined()]))
  })
  raw["onerror"] = @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
    let err = match @JsRuntime.identity_option(raw["error"]) {
      Some(e) => e
      None => @JsRuntime.any("IDBTransaction error")
    }
    ignore(bag["reject"].invoke([err]))
  })
  raw["onabort"] = @JsRuntime.from_fn1(fn(_ev : @JsRuntime.Any) {
    let err = match @JsRuntime.identity_option(raw["error"]) {
      Some(e) => e
      None => @JsRuntime.any("IDBTransaction aborted")
    }
    ignore(bag["reject"].invoke([err]))
  })
  let p : @JsRuntime.Promise[Unit] = bag["promise"].cast()
  p.wait()
}
