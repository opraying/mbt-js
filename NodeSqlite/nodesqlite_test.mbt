///|
test "NodeSqlite DatabaseSync, StatementSync, and transaction" {
  if !@NodeSqlite.is_available() {
    return
  }
  let db = @NodeSqlite.DatabaseSync::in_memory()
  assert_true(db.is_open())
  assert_false(db.is_transaction())
  db.exec("CREATE TABLE items (id INTEGER PRIMARY KEY, label TEXT, qty INT)")
  let ins = db.prepare("INSERT INTO items (label, qty) VALUES (?, ?)")
  let ch = ins.run_params([@NodeSqlite.Text("apple"), @NodeSqlite.Int(3)])
  assert_eq(ch.changes(), 1.0)
  assert_eq(ch.last_insert_rowid(), 1.0)
  assert_eq(ch.changes_i64(), 1L)
  assert_eq(ch.last_insert_rowid_i64(), 1L)

  let sel = db.prepare("SELECT id, label, qty FROM items WHERE label = ?")
  assert_eq(sel.columns().length(), 3)
  assert_eq(sel.columns()[1].name(), "label")
  let row = sel.get_params([@NodeSqlite.Text("apple")]).unwrap()
  assert_eq((row.get("qty").cast() : Int32), 3)
  assert_eq(sel.all_params([@NodeSqlite.Text("apple")]).length(), 1)
  assert_eq(
    sel.iterate_params([@NodeSqlite.Text("apple")]).to_array().length(),
    1,
  )

  if !@JsRuntime.is_bun() {
    ins.set_read_big_ints(true)
    sel.set_read_big_ints(true)
    let big_ch = ins.run_params([
      @NodeSqlite.Text("big"),
      @NodeSqlite.Int64(9007199254740993L),
    ])
    assert_eq(big_ch.changes(), 1.0)
    assert_eq(big_ch.changes_i64(), 1L)
    let big_row = sel.get_params([@NodeSqlite.Text("big")]).unwrap()
    assert_eq(
      @JsRuntime.num_to_i64_trunc(big_row.get("qty")),
      9007199254740993L,
    )
    sel.set_read_big_ints(false)
    ins.set_read_big_ints(false)
    ignore(db.exec("DELETE FROM items WHERE label = 'big'"))
  }

  db.transaction(() => {
    ignore(ins.run_params([@NodeSqlite.Text("banana"), @NodeSqlite.Int(5)]))
  })
  assert_eq(db.prepare("SELECT * FROM items").all().length(), 2)

  let rolled_back = try {
    db.transaction(() => {
      ignore(ins.run_params([@NodeSqlite.Text("cherry"), @NodeSqlite.Int(9)]))
      fail("rollback")
    })
    false
  } catch {
    _ => true
  }
  assert_true(rolled_back)
  assert_eq(db.prepare("SELECT * FROM items").all().length(), 2)

  if !@JsRuntime.is_bun() {
    let snap = db.serialize()
    assert_true(snap.length() > 0)
  }
  db.close()
  assert_false(db.is_open())
}
