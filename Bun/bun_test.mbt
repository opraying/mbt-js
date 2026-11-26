///|
test "Bun is_available guard on non-Bun hosts" {
  if !@Bun.is_available() {
    let unavailable = try {
      ignore(@Bun.version())
      false
    } catch {
      e => e.is_unavailable()
    }
    assert_true(unavailable)
    return
  }
  assert_true(@Bun.version().length() > 0)
  assert_true(@Bun.revision().length() > 0)
  assert_true(@Bun.cwd().length() > 0)
  assert_true(@Bun.is_main_thread())
  assert_true(@Bun.nanoseconds() >= 0.0)
  assert_eq(@Bun.escape_html("<a>&\"b'"), "&lt;a&gt;&amp;&quot;b&#x27;")
  assert_eq(@Bun.string_width("hello"), 5)
  assert_eq(@Bun.strip_ansi("\u001b[31mred\u001b[0m"), "red")
  assert_true(
    @Bun.deep_equals(
      @JsRuntime.any([1, 2]),
      @JsRuntime.any([1, 2]),
      strict=true,
    ),
  )
  assert_true(@Bun.random_uuid_v7().length() == 36)
  assert_eq(
    @Bun.random_uuid_v5("hello", "6ba7b810-9dad-11d1-80b4-00c04fd430c8").length(),
    36,
  )
  assert_true(@Bun.which("bun") is Some(_))
  assert_eq(@Bun.color("rebeccapurple"), Some("#663399"))
  assert_true(@Bun.color("not-a-valid-color-xyz") is None)
  let tok = @Bun.csrf_generate("mbt-js-csrf-secret-key-32-bytes!!")
  assert_true(@Bun.csrf_verify(tok, secret="mbt-js-csrf-secret-key-32-bytes!!"))
  assert_false(
    @Bun.csrf_verify("invalid", secret="mbt-js-csrf-secret-key-32-bytes!!"),
  )
}

///|
test "Bun compression, hashing, formats, semver, glob, transpiler, cookies" {
  if !@Bun.is_available() {
    return
  }
  let raw = b"hello-bun-mbt-js"
  assert_eq(@Bun.gunzip_sync(@Bun.gzip_sync(raw)), raw)
  assert_eq(@Bun.inflate_sync(@Bun.deflate_sync(raw)), raw)
  assert_eq(
    @Bun.zstd_decompress_sync(@Bun.zstd_compress_sync(raw, level=3)),
    raw,
  )

  assert_eq(@Bun.sha(raw).length(), 32)
  assert_true(@Bun.hash(b"hello") != 0L)
  assert_eq(@Bun.hash_crc32(b"abc"), 891568578.0)
  assert_true(@Bun.hash_wyhash(b"hello") != 0L)
  let hasher = @Bun.CryptoHasher::new("sha256")
  ignore(hasher.update_text("abc"))
  assert_eq(
    hasher.digest_encoding("hex"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )

  let sink = @Bun.ArrayBufferSink::new()
  sink.start(as_uint8_array=true)
  ignore(sink.write(b"ab"))
  ignore(sink.write(b"cd"))
  assert_eq(sink.end(), b"abcd")

  assert_true(@Bun.semver_satisfies("1.4.4", ">=1.0.0 <2.0.0"))
  assert_eq(@Bun.semver_order("1.0.0", "2.0.0"), -1)

  let toml_obj = @Bun.toml_parse("title = \"bun\"\ncount = 3")
  assert_eq((toml_obj.get("title").cast() : String), "bun")
  assert_eq((@Bun.json5_parse("{a: 1,}").get("a").cast() : Int32), 1)
  assert_eq(
    (@Bun.jsonc_parse("{\"k\": /* c */ true}").get("k").cast() : Bool),
    true,
  )
  assert_eq((@Bun.yaml_parse("name: mbt").get("name").cast() : String), "mbt")

  let hashed = @Bun.password_hash_sync("s3cr3t", algorithm="bcrypt", cost=4)
  assert_true(@Bun.password_verify_sync("s3cr3t", hashed))
  assert_false(@Bun.password_verify_sync("wrong", hashed))

  let cookie = @Bun.Cookie::new(
    "sid",
    "xyz",
    http_only=true,
    secure=true,
    path="/",
  )
  assert_eq(cookie.name(), "sid")
  assert_eq(cookie.value(), "xyz")
  assert_true(cookie.http_only())
  assert_true(cookie.serialize().contains("sid=xyz"))
  let parsed = @Bun.Cookie::parse("token=ok42; HttpOnly; Path=/api")
  assert_eq(parsed.name(), "token")
  assert_eq(parsed.value(), "ok42")
  assert_true(parsed.http_only())

  let cmap = @Bun.CookieMap::new(init="a=1; b=2")
  assert_eq(cmap.get("a"), Some("1"))
  cmap.set("c", "3")
  assert_true(cmap.has("c"))
  assert_eq(cmap.size(), 3)

  let glob = @Bun.Glob::new("*.mbt")
  assert_true(glob.match_("main.mbt"))
  assert_false(glob.match_("main.ts"))
  let matched = glob.scan_files_sync(cwd="Bun", only_files=true)
  assert_true(matched.contains("typed.mbt"))

  let tr = @Bun.Transpiler::new(loader="ts")
  let js_out = tr.transform_sync("const x: number = 1; export default x;")
  assert_true(js_out.contains("const x = 1"))
  let scanned = tr.scan_imports("import a from './dep.ts';")
  assert_eq(scanned.length(), 1)
  assert_eq(scanned[0].path(), "./dep.ts")
  assert_eq(scanned[0].kind(), "import-statement")

  let sync_proc = @Bun.spawn_sync(["echo", "bun-sync-ok"])
  assert_true(sync_proc.success())
  assert_eq(sync_proc.exit_code(), 0)
  assert_true(sync_proc.stdout_text().contains("bun-sync-ok"))
}

///|
async test "Bun async file I/O, zstd, spawn, and serve_fetch" {
  if !@Bun.is_available() {
    return
  }
  @Bun.sleep(1.0)
  let raw = b"async-zstd-payload"
  let c = @Bun.zstd_compress(raw)
  assert_eq(@Bun.zstd_decompress(c), raw)

  let dir = @NodeFs.mkdtemp_sync(@NodePath.join(@NodeOs.tmpdir(), "mbt-bun-"))
  let path = @NodePath.join(dir, "hello.txt")
  ignore(@Bun.write_text(path, "bun-file-ok"))
  let bf = @Bun.file(path)
  assert_true(bf.exists())
  assert_eq(bf.text(), "bun-file-ok")
  assert_eq(bf.bytes(), b"bun-file-ok")
  assert_eq(bf.as_blob().size(), 11.0)
  assert_eq(@Bun.readable_stream_to_text(bf.stream()), "bun-file-ok")
  assert_eq(@Bun.mmap_bytes(path), b"bun-file-ok")
  let wpath = @NodePath.join(dir, "sink.txt")
  let sink = @Bun.file(wpath).writer()
  assert_true(sink.write_text("sink-") > 0.0)
  assert_true(sink.write(b"ok") > 0.0)
  ignore(sink.end())
  assert_eq(@Bun.file(wpath).text(), "sink-ok")
  bf.unlink()
  @Bun.file(wpath).unlink()
  @NodeFs.rm_sync(dir, recursive=true, force=true)

  let proc = @Bun.spawn(["echo", "bun-async-ok"], stdout="pipe")
  assert_eq(proc.exited(), 0)
  assert_true(proc.stdout_text().contains("bun-async-ok"))

  let srv = @Bun.serve_fetch_async(
    async fn(req, _s) {
      @JsRuntime.sleep_ms(0)
      let u = @Url.URL::new(req.url())
      @Fetch.Response::new(body=@Fetch.BodyInit::Text("path=" + u.pathname()))
    },
    port=0,
    hostname="127.0.0.1",
  )
  let body = @Fetch.fetch_text("http://127.0.0.1:\{srv.port()}/ping")
  assert_eq(body, "path=/ping")
  srv.stop(close_active_connections=true)

  // End-to-end serve_websocket (HTTP fallback + WebSocket upgrade & echo)
  let ws_srv = @Bun.serve_websocket(
    fn(req, s) {
      let u = @Url.URL::new(req.url()) catch { _ => return None }
      if u.pathname() == "/ws" && (s.upgrade(req) catch { _ => false }) {
        None
      } else {
        Some(@Fetch.Response::new(body=@Fetch.BodyInit::Text("http-fallback"))) catch {
          _ => None
        }
      }
    },
    on_message=fn(sock, msg) {
      ignore(sock.send_text("echo:" + msg.to_string())) catch {
        _ => ()
      }
    },
    port=0,
    hostname="127.0.0.1",
  )
  assert_eq(
    @Fetch.fetch_text("http://127.0.0.1:\{ws_srv.port()}/other"),
    "http-fallback",
  )
  let client = @WebSocket.WebSocket::new("ws://127.0.0.1:\{ws_srv.port()}/ws")
  let ws_bag = @JsRuntime.Promise::with_resolvers()
  let open_sub = client.on_open(fn(_e) {
    client.send("hi-ws") catch {
      _ => ()
    }
  })
  let msg_sub = client.on_message(fn(m) {
    match m {
      Text(t) => ignore(ws_bag.get("resolve").invoke([@JsRuntime.any(t)]))
      _ => ()
    }
  })
  let ws_p : @JsRuntime.Promise[String] = ws_bag.get("promise").cast()
  assert_true(ws_p.wait() == "echo:hi-ws")
  open_sub.cancel()
  msg_sub.cancel()
  client.close()
  ws_srv.stop(close_active_connections=true)

  // Archive, FileSystemRouter, and Bun.dns inspection
  let arch = @Bun.Archive::new(
    @JsRuntime.from_entries([("hello.txt", @JsRuntime.any("arch-ok"))]),
  )
  assert_true(arch.bytes().length() > 0)
  let rdir = @NodeFs.mkdtemp_sync(@NodePath.join(@NodeOs.tmpdir(), "mbt-fsr-"))
  defer (@NodeFs.rm_sync(rdir, recursive=true, force=true) catch { _ => () })
  @NodeFs.write_file_sync(@NodePath.join(rdir, "index.ts"), "export default 1;")
  let router = @Bun.FileSystemRouter::new(style="nextjs", dir=rdir)
  assert_true(router.match_("/") is Some(_))
  assert_true(@Bun.dns_get_servers().length() >= 0)
  ignore(@Bun.dns_get_cache_stats())
}
