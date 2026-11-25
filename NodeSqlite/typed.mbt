///|
/// - **Overlay**: sum-view
/// Typed parameter values accepted by `@NodeSqlite.StatementSync` queries.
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
/// Open an in-memory `node:sqlite` `DatabaseSync` (`new DatabaseSync(":memory:")`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/sqlite.html
pub fn DatabaseSync::in_memory(
  enable_foreign_key_constraints? : Bool,
) -> DatabaseSync raise @JsRuntime.JsError {
  DatabaseSync::new(":memory:", enable_foreign_key_constraints?)
}

///|
/// Execute a prepared `StatementSync` with typed `SqlParam` values,
/// returning `StatementResultingChanges`.
/// Docs: https://nodejs.org/api/sqlite.html#statementrunnamedparameters-anonymousparameters
pub fn StatementSync::run_params(
  self : StatementSync,
  params : ArrayView[SqlParam],
) -> StatementResultingChanges raise @JsRuntime.JsError {
  self.run_raw_params(sql_params_to_js(params))
}

///|
/// Execute a prepared `StatementSync` with raw JS parameter values (e.g. named objects),
/// returning `StatementResultingChanges`.
/// Docs: https://nodejs.org/api/sqlite.html#statementrunnamedparameters-anonymousparameters
pub fn StatementSync::run_raw_params(
  self : StatementSync,
  params : ArrayView[@JsRuntime.Any],
) -> StatementResultingChanges raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    self.as_any().call_method("run", params.to_owned()),
  )
}

///|
/// Execute a prepared `StatementSync` with typed `SqlParam` values and return the
/// first row (`None` when no rows match).
/// Docs: https://nodejs.org/api/sqlite.html#statementgetnamedparameters-anonymousparameters
pub fn StatementSync::get_params(
  self : StatementSync,
  params : ArrayView[SqlParam],
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  self.get_raw_params(sql_params_to_js(params))
}

///|
/// Execute a prepared `StatementSync` with raw JS parameter values and return the
/// first row (`None` when no rows match).
/// Docs: https://nodejs.org/api/sqlite.html#statementgetnamedparameters-anonymousparameters
pub fn StatementSync::get_raw_params(
  self : StatementSync,
  params : ArrayView[@JsRuntime.Any],
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  @JsRuntime.identity_option(
    self.as_any().call_method("get", params.to_owned()),
  )
}

///|
/// Execute a prepared `StatementSync` with typed `SqlParam` values and return all rows.
/// Docs: https://nodejs.org/api/sqlite.html#statementallnamedparameters-anonymousparameters
pub fn StatementSync::all_params(
  self : StatementSync,
  params : ArrayView[SqlParam],
) -> Array[@JsRuntime.Any] raise @JsRuntime.JsError {
  self.all_raw_params(sql_params_to_js(params))
}

///|
/// Execute a prepared `StatementSync` with raw JS parameter values and return all rows.
/// Docs: https://nodejs.org/api/sqlite.html#statementallnamedparameters-anonymousparameters
pub fn StatementSync::all_raw_params(
  self : StatementSync,
  params : ArrayView[@JsRuntime.Any],
) -> Array[@JsRuntime.Any] raise @JsRuntime.JsError {
  let raw : FixedArray[@JsRuntime.Any] = self
    .as_any()
    .call_method("all", params.to_owned())
    .cast()
  Array::from_fixed_array(raw)
}

///|
/// Lazily iterate rows from a prepared `StatementSync` with typed `SqlParam` values.
/// Docs: https://nodejs.org/api/sqlite.html#statementiteratenamedparameters-anonymousparameters
pub fn StatementSync::iterate_params(
  self : StatementSync,
  params : ArrayView[SqlParam],
) -> Iter[@JsRuntime.Any] raise @JsRuntime.JsError {
  self.iterate_raw_params(sql_params_to_js(params))
}

///|
/// Lazily iterate rows from a prepared `StatementSync` with raw JS parameter values.
/// Docs: https://nodejs.org/api/sqlite.html#statementiteratenamedparameters-anonymousparameters
pub fn StatementSync::iterate_raw_params(
  self : StatementSync,
  params : ArrayView[@JsRuntime.Any],
) -> Iter[@JsRuntime.Any] raise @JsRuntime.JsError {
  let it = self.as_any().call_method("iterate", params.to_owned())
  @JsRuntime.iter_of(it)
}

fn DatabaseSync::rollback_quiet(self : DatabaseSync) -> Unit {
  self.exec("ROLLBACK") catch {
    _ => ()
  }
}

///|
/// Execute `f` inside a SQLite transaction (`BEGIN` / `COMMIT`, with automatic
/// `ROLLBACK` if `f` raises).
/// Docs: https://nodejs.org/api/sqlite.html
pub fn[T] DatabaseSync::transaction(
  self : DatabaseSync,
  f : () -> T raise,
) -> T raise {
  self.exec("BEGIN")
  errdefer self.rollback_quiet()
  let out = f()
  self.exec("COMMIT")
  out
}
