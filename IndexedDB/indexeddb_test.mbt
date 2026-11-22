///|
test "indexedDB skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("indexedDB")) {
    ()
  } else {
    let req : @IndexedDB.IDBOpenDBRequest = @IndexedDB.open(
      "mbt-js-test",
      version=1,
    )
    ignore(req.result())
    ignore(@IndexedDB.delete_database("mbt-js-test"))
    ignore(@IndexedDB.IDBKeyRange::only(@JsRuntime.any(1)))
    ignore(
      @IndexedDB.IDBKeyRange::bound(
        @JsRuntime.any(0),
        @JsRuntime.any(2),
        lower_open=true,
        upper_open=false,
      ),
    )
    ignore(@IndexedDB.IDBKeyRange::lower_bound(@JsRuntime.any(0), open=true))
    ignore(@IndexedDB.IDBKeyRange::upper_bound(@JsRuntime.any(2), open=true))
    ignore(@IndexedDB.IDBIndex::get)
    ignore(@IndexedDB.IDBIndex::name)
    ignore(@IndexedDB.IDBIndex::count)
    ignore(@IndexedDB.IDBCursor::continue_)
    ignore(@IndexedDB.IDBCursor::key)
    ignore(@IndexedDB.IDBCursor::value)
    ignore(@IndexedDB.IDBCursor::primary_key)
    ignore(@IndexedDB.IDBCursor::advance)
    ignore(@IndexedDB.IDBObjectStore::index)
    ignore(fn(db : @IndexedDB.IDBDatabase) raise @JsRuntime.JsError {
      let store = db.create_object_store(
        "s",
        key_path="id",
        auto_increment=true,
      )
      ignore(store.create_index("idx", "k", unique=true, multi_entry=false))
      ignore(store.put(@JsRuntime.any(1), key=@JsRuntime.any("k1")))
      ignore(store.add(@JsRuntime.any(2), key=@JsRuntime.any("k2")))
      let tx = db.transaction_many(["s"], mode="readwrite")
      ignore(tx)
    })
    ignore(@IndexedDB.IDBObjectStore::count)
    ignore(@IndexedDB.IDBObjectStore::clear)
    ignore(@IndexedDB.IDBObjectStore::get_all)
    ignore(@IndexedDB.IDBObjectStore::get_all_keys)
    ignore(@IndexedDB.IDBTransaction::mode)
    ignore(@IndexedDB.IDBRequest::set_onsuccess)
    ignore(@IndexedDB.IDBRequest::set_onerror)
    ignore(@IndexedDB.IDBOpenDBRequest::set_onupgradeneeded)
    let _t : @IndexedDB.IDBTransaction? = None
    let _s : @IndexedDB.IDBObjectStore? = None
    let _r : @IndexedDB.IDBRequest? = None
    let _i : @IndexedDB.IDBIndex? = None
    let _c : @IndexedDB.IDBCursor? = None
  }
}

///|
async test "indexedDB async helpers compile-checked skip when missing" {
  if @IndexedDB.is_available() {
    let db = @IndexedDB.open_async(
      "mbt-js-async-test",
      version=1,
      on_upgrade=fn(d, _old_v, _new_v) {
        try {
          ignore(d.create_object_store("items", key_path="id"))
        } catch {
          _ => ()
        }
      },
    )
    let tx = db.transaction_many(["items"], mode="readwrite")
    let store = tx.object_store("items")
    let put_req : @IndexedDB.IDBRequest = @JsRuntime.from_any(
      store.put(@JsRuntime.from_entries([("id", @JsRuntime.any(1))])),
    )
    ignore(put_req.wait())
    tx.wait_complete()
    db.close()
    ignore(@IndexedDB.delete_database("mbt-js-async-test"))
  }
}
///|
test "feature detection: IndexedDB absent on Node raises is_unavailable" {
  if @IndexedDB.is_available() {
    // Browser / Deno host: the guard lets calls through.
    ignore(@IndexedDB.IDBKeyRange::only(@JsRuntime.any(1)))
  } else {
    let e = try {
      ignore(@IndexedDB.open("mbt-js-feature-detection"))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
    assert_eq(e.code(), 9)
  }
}
