///|
test "localStorage skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("localStorage")) {
    ()
  } else {
    @Storage.local_storage_set_item("mbt-js-test", "1")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), Some("1"))
    @Storage.local_storage_remove_item("mbt-js-test")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), None)
    @Storage.local_storage_set_item("mbt-js-k1", "v1")
    assert_true(@Storage.local_storage_length() >= 1)
    ignore(@Storage.local_storage_key(0))
    ignore(@Storage.local_storage_keys())
    @Storage.local_storage_clear()
    assert_eq(@Storage.local_storage_length(), 0)
  }
}

///|
test "sessionStorage skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("sessionStorage")) {
    ()
  } else {
    @Storage.session_storage_set_item("mbt-js-test", "1")
    assert_eq(@Storage.session_storage_get_item("mbt-js-test"), Some("1"))
    @Storage.session_storage_remove_item("mbt-js-test")
    assert_eq(@Storage.session_storage_get_item("mbt-js-test"), None)
    @Storage.session_storage_set_item("mbt-js-k2", "v2")
    assert_true(@Storage.session_storage_length() >= 1)
    ignore(@Storage.session_storage_key(0))
    ignore(@Storage.session_storage_keys())
    @Storage.session_storage_clear()
    assert_eq(@Storage.session_storage_length(), 0)
  }
}

///|
extern "js" fn save_local_storage_desc() -> @JsRuntime.Any =
  #| () => Object.getOwnPropertyDescriptor(globalThis, "localStorage") ?? null

///|
extern "js" fn restore_local_storage_desc(desc : @JsRuntime.Any) -> Unit =
  #| (desc) => {
  #|   if (desc) Object.defineProperty(globalThis, "localStorage", desc);
  #|   else delete globalThis.localStorage;
  #| }

///|
extern "js" fn install_throwing_local_storage_getter() -> Unit =
  #| () => {
  #|   Object.defineProperty(globalThis, "localStorage", {
  #|     configurable: true,
  #|     get() {
  #|       const err = new Error("Access is denied for this document.");
  #|       err.name = "SecurityError";
  #|       throw err;
  #|     },
  #|   });
  #| }

///|
extern "js" fn install_throwing_local_storage_methods() -> Unit =
  #| () => {
  #|   const deny = () => {
  #|     const err = new Error("Storage disabled");
  #|     err.name = "SecurityError";
  #|     throw err;
  #|   };
  #|   Object.defineProperty(globalThis, "localStorage", {
  #|     configurable: true,
  #|     writable: true,
  #|     value: { getItem: deny, setItem: deny, removeItem: deny, clear: deny },
  #|   });
  #| }

///|
extern "js" fn install_fake_local_storage() -> Unit =
  #| () => {
  #|   const m = new Map();
  #|   Object.defineProperty(globalThis, "localStorage", {
  #|     configurable: true,
  #|     writable: true,
  #|     value: {
  #|       getItem: (k) => (m.has(k) ? m.get(k) : null),
  #|       setItem: (k, v) => m.set(k, String(v)),
  #|       removeItem: (k) => m.delete(k),
  #|       clear: () => m.clear(),
  #|     },
  #|   });
  #| }

///|
test "safe_storage fallback on SecurityError and pass-through on real localStorage" {
  let saved = save_local_storage_desc()
  @Storage.safe_storage_clear()

  // 1. Throwing getter (ADR-5 about:blank / sandboxed iframe)
  install_throwing_local_storage_getter()
  assert_eq(@Storage.safe_storage_get("k1"), None)
  @Storage.safe_storage_set("k1", "v1")
  @Storage.safe_storage_set("k2", "v2")
  assert_eq(@Storage.safe_storage_get("k1"), Some("v1"))
  assert_eq(@Storage.safe_storage_get("k2"), Some("v2"))
  @Storage.safe_storage_remove("k1")
  assert_eq(@Storage.safe_storage_get("k1"), None)
  assert_eq(@Storage.safe_storage_get("k2"), Some("v2"))
  @Storage.safe_storage_clear()
  assert_eq(@Storage.safe_storage_get("k2"), None)

  // 2. Throwing methods on localStorage object
  install_throwing_local_storage_methods()
  @Storage.safe_storage_set("km", "vm")
  assert_eq(@Storage.safe_storage_get("km"), Some("vm"))
  @Storage.safe_storage_clear()
  assert_eq(@Storage.safe_storage_get("km"), None)

  // 3. Working localStorage pass-through
  install_fake_local_storage()
  @Storage.safe_storage_set("real", "yes")
  assert_eq(@Storage.safe_storage_get("real"), Some("yes"))
  let ls = @JsRuntime.global_this()["localStorage"]
  assert_eq(ls.call("getItem", [@JsRuntime.any("real")]).cast(), "yes")
  @Storage.safe_storage_remove("real")
  assert_eq(@Storage.safe_storage_get("real"), None)
  @Storage.safe_storage_set("a", "1")
  @Storage.safe_storage_clear()
  assert_eq(@Storage.safe_storage_get("a"), None)

  restore_local_storage_desc(saved)
}

///|
extern "js" fn make_mock_storage() -> @JsRuntime.Any =
  #| () => {
  #|   const m = new Map();
  #|   return {
  #|     get length() { return m.size; },
  #|     key: (i) => {
  #|       if (i < 0 || i >= m.size) return null;
  #|       return Array.from(m.keys())[i] ?? null;
  #|     },
  #|     getItem: (k) => (m.has(k) ? m.get(k) : null),
  #|     setItem: (k, v) => m.set(k, String(v)),
  #|     removeItem: (k) => m.delete(k),
  #|     clear: () => m.clear(),
  #|   };
  #| }

///|
test "Storage::* typed helpers and safe_storage_* typed helpers" {
  let st : @Storage.Storage = @JsRuntime.from_any(make_mock_storage())
  assert_false(st.has("missing"))
  assert_eq(st.get_or("missing", "fallback"), "fallback")
  st.set_many([
    ("a", "1"),
    ("b", "-42"),
    ("flag", "true"),
    ("off", "false"),
    ("bad", "12x"),
  ])
  assert_true(st.has("a"))
  assert_eq(st.get_or("a", "fallback"), "1")
  assert_eq(st.get_int("a"), Some(1))
  assert_eq(st.get_int("b"), Some(-42))
  assert_eq(st.get_int("bad"), None)
  assert_eq(st.get_int("missing"), None)
  st.set_int("count", 99)
  assert_eq(st.get_int("count"), Some(99))
  assert_eq(st.get_bool("flag"), Some(true))
  assert_eq(st.get_bool("off"), Some(false))
  assert_eq(st.get_bool("bad"), None)
  st.set_bool("enabled", true)
  assert_eq(st.get_bool("enabled"), Some(true))
  assert_true(st.keys().contains("count"))
  assert_true(st.entries().contains(("count", "99")))
  st.remove_many(["a", "b"])
  assert_false(st.has("a"))
  assert_false(st.has("b"))

  let saved = save_local_storage_desc()
  install_throwing_local_storage_getter()
  @Storage.safe_storage_clear()
  assert_false(@Storage.safe_storage_has("k"))
  assert_eq(@Storage.safe_storage_get_or("k", "d"), "d")
  @Storage.safe_storage_set_many([("x", "7"), ("ok", "false")])
  assert_true(@Storage.safe_storage_has("x"))
  assert_eq(@Storage.safe_storage_get_or("x", "d"), "7")
  assert_eq(@Storage.safe_storage_get_int("x"), Some(7))
  assert_eq(@Storage.safe_storage_get_bool("ok"), Some(false))
  @Storage.safe_storage_set_int("n", -5)
  @Storage.safe_storage_set_bool("yes", true)
  assert_eq(@Storage.safe_storage_get_int("n"), Some(-5))
  assert_eq(@Storage.safe_storage_get_bool("yes"), Some(true))
  @Storage.safe_storage_remove_many(["x", "n"])
  assert_false(@Storage.safe_storage_has("x"))
  assert_false(@Storage.safe_storage_has("n"))
  @Storage.safe_storage_clear()
  restore_local_storage_desc(saved)
}
