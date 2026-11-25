///|
fn names(xs : Array[HostApi]) -> Array[String] {
  let out : Array[String] = []
  for x in xs {
    out.push(name(x))
  }
  out
}

///|
fn has(xs : Array[String], n : String) -> Bool {
  for x in xs {
    if x == n {
      return true
    }
  }
  false
}

///|
test "phase1 has fetch and AbortController" {
  let n = names(phase1())
  assert_true(has(n, "AbortController"))
  assert_true(has(n, "Request"))
  assert_true(has(n, "ReadableStream"))
  assert_true(has(n, "URL"))
  assert_true(has(n, "JSON"))
}

///|
test "forbidden keeps legacy non-standard globals and allows browser DOM packages" {
  assert_true(is_forbidden("ActiveXObject"))
  assert_true(is_forbidden("DocumentAll"))
  assert_false(is_forbidden("Document"))
  assert_false(is_forbidden("HTMLElement"))
  assert_false(is_forbidden("Window"))
  assert_false(is_forbidden("AbortController"))
  assert_false(is_forbidden("Request"))
}

///|
test "phase1 packages do not include Node or browser DOM" {
  let pkgs = phase1_packages()
  assert_true(has(pkgs, "Fetch"))
  assert_true(has(pkgs, "Url"))
  assert_true(has(pkgs, "Streams"))
  assert_false(has(pkgs, "NodeFs"))
  assert_false(has(pkgs, "IndexedDB"))
  assert_false(has(pkgs, "Dom"))
  assert_false(has(pkgs, "Canvas"))
  assert_false(has(pkgs, "Window"))
  assert_false(has(pkgs, "WebGPU"))
}

///|
test "browser_dom_packages are 16 topologically ordered layers above rank 0" {
  let pkgs = browser_dom_packages()
  assert_eq(pkgs.length(), 16)
  assert_eq(pkgs[0], "Geometry")
  assert_eq(pkgs[1], "Dom")
  assert_eq(pkgs[7], "Html")
  assert_eq(pkgs[8], "Canvas")
  assert_eq(pkgs[15], "BrowserSystem")
  assert_eq(pkg_rank("Fetch"), 0)
  assert_eq(pkg_rank("Event"), 0)
  for i, p in pkgs {
    assert_eq(pkg_rank(p), i + 1)
  }
  let p2 = phase2_packages()
  for p in ["Dom", "Canvas", "Window", "WebGPU"] {
    assert_true(has(p2, p))
  }
}

///|
test "phase2 lists exist and stay at phase 2" {
  for api in browser_non_dom() {
    assert_eq(phase(api), 2)
  }
  for api in node_apis() {
    assert_eq(phase(api), 2)
  }
  for api in bun_apis() {
    assert_eq(phase(api), 2)
  }
  assert_true(has(names(bun_apis()), "Bun"))
  assert_true(has(names(bun_apis()), "Database"))
  assert_true(has(names(bun_apis()), "bunFfi"))
  assert_true(has(names(bun_apis()), "bunJsc"))
  assert_true(has(names(node_apis()), "DatabaseSync"))
  assert_true(has(names(node_apis()), "nodeUrl"))
  assert_true(has(names(node_apis()), "fs"))
  assert_true(has(names(browser_non_dom()), "indexedDB"))
  assert_true(has(names(browser_non_dom()), "BroadcastChannel"))
  assert_true(has(names(browser_non_dom()), "caches"))
  assert_true(has(names(node_apis()), "fsPromises"))
  assert_true(has(names(node_apis()), "nodeCrypto"))
  assert_true(has(names(node_apis()), "timers"))
  assert_true(has(names(node_apis()), "util"))
  assert_true(has(names(node_apis()), "ThreadWorker"))
  assert_true(has(names(ecma_builtins()), "Temporal"))
  assert_true(has(names(ecma_builtins()), "TypeError"))
  assert_true(has(names(ecma_builtins()), "Collator"))
  assert_true(has(names(browser_non_dom()), "IDBTransaction"))
  assert_true(has(names(browser_non_dom()), "Cache"))
  assert_true(has(names(browser_non_dom()), "ServiceWorkerContainer"))
  assert_true(has(names(browser_non_dom()), "SharedWorker"))
  assert_true(has(names(browser_non_dom()), "cookieStore"))
  assert_true(has(names(browser_non_dom()), "Permissions"))
  assert_true(has(names(browser_non_dom()), "WebTransport"))
  assert_true(has(names(browser_non_dom()), "IDBKeyRange"))
  assert_true(has(names(node_apis()), "assert"))
  assert_true(has(names(node_apis()), "streamPromises"))
  assert_true(has(names(node_apis()), "StringDecoder"))
  assert_true(has(names(node_apis()), "cluster"))
  assert_true(has(names(node_apis()), "vm"))
  assert_true(has(names(node_apis()), "http2"))
  assert_true(has(names(node_apis()), "dgram"))
  assert_true(has(names(node_apis()), "tty"))
  assert_true(has(names(node_apis()), "Http2Stream"))
  assert_true(has(names(node_apis()), "events"))
  assert_true(has(names(node_apis()), "ReadlineInterface"))
  assert_true(has(names(ecma_builtins()), "ListFormat"))
  assert_true(has(names(ecma_builtins()), "PlainDateTime"))
}

///|
test "no forbidden name in wintercg interfaces" {
  for api in wintercg_interfaces() {
    assert_false(is_forbidden(name(api)))
  }
}
