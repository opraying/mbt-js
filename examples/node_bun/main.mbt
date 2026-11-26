///|
async fn main {
  let rt = @JsRuntime.runtime_name()
  let esm_mod = @JsRuntime.import_module(
    "data:text/javascript,export const msg='esm-ok'",
  )
  let msg : String = esm_mod.get("msg").cast()

  // node:url + node:sqlite (when available; Bun 1.3 ships bun:sqlite instead).
  let file_url = @NodeUrl.path_to_file_url("/tmp/mbt-js-check")
  let roundtrip_path = @NodeUrl.file_url_to_path_url(file_url)
  let sql_name = if @NodeSqlite.is_available() {
    let db = @NodeSqlite.DatabaseSync::in_memory()
    db.exec("CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT)")
    let ins = db.prepare("INSERT INTO items (name) VALUES (?)")
    let ch = ins.run_params([@NodeSqlite.Text("esm")])
    let sel = db.prepare("SELECT name FROM items WHERE id = ?")
    let row = sel
      .get_params([@NodeSqlite.Int64(ch.last_insert_rowid_i64())])
      .unwrap()
    let n : String = row.get("name").cast()
    db.close()
    n
  } else {
    "unavailable"
  }

  if @Bun.is_available() {
    let bdb = @BunSqlite.Database::in_memory()
    ignore(bdb.exec("CREATE TABLE t (v TEXT)"))
    ignore(
      bdb
      .prepare("INSERT INTO t VALUES (?)")
      .run_params([@BunSqlite.Text("bun")]),
    )
    let brow = bdb.query("SELECT v FROM t").get().unwrap()
    let bv : String = brow.get("v").cast()
    bdb.close()

    let compressed = @Bun.zstd_compress_sync(b"hello-bun-zstd")
    let restored = @Bun.zstd_decompress_sync(compressed)
    let uuid = @Bun.random_uuid_v7()
    let srv = @Bun.serve_fetch(
      fn(_req, _s) {
        @Fetch.Response::new(body=@Fetch.BodyInit::Text("ok:" + bv)) catch {
          e => abort("\{e}")
        }
      },
      port=0,
      hostname="127.0.0.1",
    )
    let body = @Fetch.fetch_text("http://127.0.0.1:\{srv.port()}/")
    srv.stop(close_active_connections=true)
    println(
      "runtime=\{rt} bun=\{@Bun.version()} \{msg} path=\{roundtrip_path} sqlite=\{sql_name} \{body} uuid=\{uuid.length()} zstd=\{restored == b"hello-bun-zstd"}",
    )
  } else {
    let has_sq = @NodeModule.is_builtin("node:sqlite")
    let stripped = @NodeModule.strip_typescript_types("const x: number = 1;")
    let buf = @NodeV8.serialize(@JsRuntime.any("v8-ok"))
    let v8_val : String = @NodeV8.deserialize(buf).cast()
    let r = @NodeStream.Readable::from_bytes(b"stream-esm")
    let web : @Streams.ReadableStream = @NodeStream.Readable::to_web(r)
    let back = @NodeStream.Readable::from_web(web)
    let got = back.to_bytes()
    println(
      "runtime=\{rt} \{msg} path=\{roundtrip_path} sqlite=\{sql_name} builtin=\{has_sq} ts=\{stripped.contains("const x")} \{v8_val} stream=\{got == b"stream-esm"}",
    )
  }
}
