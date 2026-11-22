///|
test "indexedDB skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("indexedDB")) {
    ()
  } else {
    let req : @IndexedDB.IDBOpenDBRequest = @IndexedDB.open("mbt-js-test")
    ignore(req.result())
    ignore(@IndexedDB.delete_database("mbt-js-test"))
    ignore(@IndexedDB.IDBKeyRange::only(@JsRuntime.any(1)))
    ignore(
      @IndexedDB.IDBKeyRange::bound(@JsRuntime.any(0), @JsRuntime.any(2)),
    )
    ignore(@IndexedDB.IDBKeyRange::lower_bound(@JsRuntime.any(0)))
    ignore(@IndexedDB.IDBKeyRange::upper_bound(@JsRuntime.any(2)))
    ignore(@IndexedDB.IDBIndex::get)
    ignore(@IndexedDB.IDBIndex::name)
    ignore(@IndexedDB.IDBIndex::count)
    ignore(@IndexedDB.IDBCursor::continue_)
    ignore(@IndexedDB.IDBCursor::key)
    ignore(@IndexedDB.IDBCursor::value)
    ignore(@IndexedDB.IDBCursor::primary_key)
    ignore(@IndexedDB.IDBCursor::advance)
    ignore(@IndexedDB.IDBObjectStore::index)
    ignore(@IndexedDB.IDBObjectStore::create_index)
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
