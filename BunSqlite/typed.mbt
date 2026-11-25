///|
/// - **Overlay**: sum-view
/// Typed parameter values accepted by `@BunSqlite.Statement` queries.
#derive(Eq, Debug)
pub(all) enum SqlParam {
  Null
  Bool(Bool)
  Int(Int)
  Int64(Int64)
  Float(Double)
  Text(String)
  Blob(Bytes)
}

///|
fn SqlParam::to_js_any(self : SqlParam) -> @JsRuntime.Any {
  match self {
    Null => @JsRuntime.null()
    Bool(v) => @JsRuntime.any(if v { 1 } else { 0 })
    Int(v) => @JsRuntime.any(v)
    Int64(v) => @JsRuntime.i64_to_js(v)
    Float(v) => @JsRuntime.any(v)
    Text(v) => @JsRuntime.any(v)
    Blob(v) => @JsRuntime.bytes_to_uint8_array(v)
  }
}

///|
fn sql_params_to_js(params : ArrayView[SqlParam]) -> Array[@JsRuntime.Any] {
  let out : Array[@JsRuntime.Any] = []
  for p in params {
    out.push(p.to_js_any())
  }
  out
}

///|
/// Open an in-memory `bun:sqlite` database (`new Database(":memory:")`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://bun.sh/docs/api/sqlite
pub fn Database::in_memory(strict? : Bool) -> Database raise @JsRuntime.JsError {
  Database::new(filename=":memory:", strict?)
}

///|
/// Execute a compiled `Statement` with typed `SqlParam` values,
/// returning `SqliteChanges`.
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::run_params(
  self : Statement,
  params : ArrayView[SqlParam],
) -> SqliteChanges raise @JsRuntime.JsError {
  self.run_raw_params(sql_params_to_js(params))
}

///|
/// Execute a compiled `Statement` with raw JS parameter values (e.g. named objects),
/// returning `SqliteChanges`.
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::run_raw_params(
  self : Statement,
  params : ArrayView[@JsRuntime.Any],
) -> SqliteChanges raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    self.as_any().call_method("run", params.to_owned()),
  )
}

///|
/// Execute a compiled `Statement` with typed `SqlParam` values and return the
/// first row (`None` when no rows match).
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::get_params(
  self : Statement,
  params : ArrayView[SqlParam],
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  self.get_raw_params(sql_params_to_js(params))
}

///|
/// Execute a compiled `Statement` with raw JS parameter values and return the
/// first row (`None` when no rows match).
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::get_raw_params(
  self : Statement,
  params : ArrayView[@JsRuntime.Any],
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  @JsRuntime.identity_option(
    self.as_any().call_method("get", params.to_owned()),
  )
}

///|
/// Execute a compiled `Statement` with typed `SqlParam` values and return all rows.
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::all_params(
  self : Statement,
  params : ArrayView[SqlParam],
) -> Array[@JsRuntime.Any] raise @JsRuntime.JsError {
  self.all_raw_params(sql_params_to_js(params))
}

///|
/// Execute a compiled `Statement` with raw JS parameter values and return all rows.
/// Docs: https://bun.sh/docs/api/sqlite#statements
pub fn Statement::all_raw_params(
  self : Statement,
  params : ArrayView[@JsRuntime.Any],
) -> Array[@JsRuntime.Any] raise @JsRuntime.JsError {
  let raw : FixedArray[@JsRuntime.Any] = self
    .as_any()
    .call_method("all", params.to_owned())
    .cast()
  Array::from_fixed_array(raw)
}

fn Database::rollback_quiet(self : Database) -> Unit {
  ignore(self.exec("ROLLBACK")) catch {
    _ => ()
  }
}

///|
/// Execute `f` inside a SQLite transaction (`BEGIN` / `COMMIT`, with automatic
/// `ROLLBACK` if `f` raises).
/// Docs: https://bun.sh/docs/api/sqlite#transactions
pub fn[T] Database::transaction(
  self : Database,
  f : () -> T raise,
) -> T raise {
  ignore(self.exec("BEGIN"))
  errdefer self.rollback_quiet()
  let out = f()
  ignore(self.exec("COMMIT"))
  out
}
