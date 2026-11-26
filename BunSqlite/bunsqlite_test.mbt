///|
test "BunSqlite Database, Statement, transaction, and feature guard" {
  if !@BunSqlite.is_available() {
    let unavailable = try {
      ignore(@BunSqlite.Database::in_memory())
      false
    } catch {
      e => e.is_unavailable()
    }
    assert_true(unavailable)
    return
  }
  let db = @BunSqlite.Database::in_memory(strict=true)
  ignore(
    db.exec("CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT, score INT)"),
  )
  let ins = db.prepare("INSERT INTO users (name, score) VALUES (?, ?)")
  let ch = ins.run_params([@BunSqlite.Text("alice"), @BunSqlite.Int(10)])
  assert_eq(ch.changes(), 1.0)
  assert_eq(ch.last_insert_rowid(), 1.0)
  assert_eq(ch.changes_i64(), 1L)
  assert_eq(ch.last_insert_rowid_i64(), 1L)

  let q = db.query("SELECT id, name, score FROM users WHERE name = ?")
  assert_eq(q.column_names(), ["id", "name", "score"])
  assert_eq(q.params_count(), 1)
  let row = q.get_params([@BunSqlite.Text("alice")]).unwrap()
  assert_eq((row.get("score").cast() : Int32), 10)
  assert_eq(q.all_params([@BunSqlite.Text("alice")]).length(), 1)

  // Committed transaction
  db.transaction(() => {
    ignore(ins.run_params([@BunSqlite.Text("bob"), @BunSqlite.Int(20)]))
  })
  assert_eq(db.query("SELECT * FROM users").all().length(), 2)

  // Rolled-back transaction on error
  let rolled_back = try {
    db.transaction(() => {
      ignore(ins.run_params([@BunSqlite.Text("carol"), @BunSqlite.Int(30)]))
      fail("boom")
    })
    false
  } catch {
    _ => true
  }
  assert_true(rolled_back)
  assert_eq(db.query("SELECT * FROM users").all().length(), 2)

  let snap = db.serialize()
  let db2 = @BunSqlite.Database::deserialize(snap, read_only=true)
  assert_eq(db2.query("SELECT * FROM users").all().length(), 2)
  db2.close()
  db.close()
}
