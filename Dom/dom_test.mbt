///|
extern "js" fn install_fake_dom() -> Unit =
  #| () => {
  #|   globalThis.__orig_dom = {
  #|     Document: globalThis.Document,
  #|     Node: globalThis.Node,
  #|     Element: globalThis.Element,
  #|     NodeList: globalThis.NodeList,
  #|     DOMTokenList: globalThis.DOMTokenList,
  #|     document: globalThis.document,
  #|   };
  #|   class Node extends EventTarget {
  #|     constructor(name) { super(); this.nodeName = name; this.childNodes = new NodeList([]); this.textContent = null; }
  #|     appendChild(c) { this.childNodes._items.push(c); return c; }
  #|   }
  #|   class NodeList {
  #|     constructor(items) { this._items = items; }
  #|     get length() { return this._items.length; }
  #|     item(i) { return i >= 0 && i < this._items.length ? this._items[i] : null; }
  #|     [Symbol.iterator]() { return this._items[Symbol.iterator](); }
  #|   }
  #|   class DOMTokenList {
  #|     constructor() { this._tokens = []; }
  #|     get length() { return this._tokens.length; }
  #|     item(i) { return i >= 0 && i < this._tokens.length ? this._tokens[i] : null; }
  #|     add(...xs) { for (const x of xs) if (!this._tokens.includes(x)) this._tokens.push(x); }
  #|     contains(x) { return this._tokens.includes(x); }
  #|     [Symbol.iterator]() { return this._tokens[Symbol.iterator](); }
  #|   }
  #|   class Element extends Node {
  #|     constructor(tag) {
  #|       super(tag.toUpperCase());
  #|       this.tagName = tag.toUpperCase();
  #|       this._attrs = new Map();
  #|       this._styles = new Map();
  #|       this.style = {
  #|         setProperty: (k, v) => this._styles.set(String(k), String(v)),
  #|         removeProperty: (k) => { const old = this._styles.get(String(k)) || ""; this._styles.delete(String(k)); return old; },
  #|         getPropertyValue: (k) => this._styles.get(String(k)) || "",
  #|       };
  #|       this.scrollLeft = 0;
  #|       this.scrollTop = 0;
  #|       this._rect = { x: 10, y: 20, left: 10, top: 20, width: 200, height: 100 };
  #|       this.classList = new DOMTokenList();
  #|       this.id = "";
  #|     }
  #|     getBoundingClientRect() { return this._rect; }
  #|     setAttribute(k, v) { this._attrs.set(k, String(v)); if (k === "id") this.id = String(v); }
  #|     getAttribute(k) { return this._attrs.has(k) ? this._attrs.get(k) : null; }
  #|     querySelector(sel) {
  #|       if (sel.startsWith("#")) {
  #|         const target = sel.slice(1);
  #|         return this.childNodes._items.find((c) => c.id === target) || null;
  #|       }
  #|       return this.childNodes._items[0] || null;
  #|     }
  #|     querySelectorAll() { return this.childNodes; }
  #|   }
  #|   class Document extends Node {
  #|     constructor() { super("#document"); this.body = new Element("body"); }
  #|     createElement(tag) { return new Element(tag); }
  #|     querySelector(sel) { return this.body.querySelector(sel); }
  #|     querySelectorAll(sel) { return this.body.querySelectorAll(sel); }
  #|   }
  #|   globalThis.Node = Node;
  #|   globalThis.Element = Element;
  #|   globalThis.Document = Document;
  #|   globalThis.NodeList = NodeList;
  #|   globalThis.DOMTokenList = DOMTokenList;
  #| }

///|
extern "js" fn uninstall_fake_dom() -> Unit =
  #| () => {
  #|   for (const k of ["Document", "Node", "Element", "NodeList", "DOMTokenList", "document"]) {
  #|     if (globalThis.__orig_dom[k] === undefined) delete globalThis[k];
  #|     else globalThis[k] = globalThis.__orig_dom[k];
  #|   }
  #|   delete globalThis.__orig_dom;
  #| }

///|
fn accept_is_node(n : &@Dom.IsNode) -> String {
  n.as_node().node_name()
}

///|
test "Dom is_available guard and synthetic DOM roundtrip" {
  if !@Dom.is_available() {
    let e = try {
      ignore(@Dom.Document::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
  install_fake_dom()
  assert_true(@Dom.is_available())
  let doc = @Dom.Document::new()
  let el = doc.create_element("div")
  el.set_attribute("id", "box")
  el.as_node().set_text_content("hello")
  assert_eq(el.get_attribute("id"), Some("box"))
  assert_eq(el.get_attribute("missing"), None)
  assert_eq(el.as_node().text_content(), Some("hello"))
  assert_eq(accept_is_node(el), "DIV")
  el.class_list().add(["btn", "primary"])
  assert_true(el.class_list().contains("btn"))
  let tokens : Array[String] = el.class_list().iter().collect()
  assert_eq(tokens, ["btn", "primary"])
  assert_eq(el.class_list()[0], Some("btn"))
  assert_eq(el.class_list()[5], None)
  let body = doc.query_selector("#missing")
  assert_true(body is None)
  let clicked : Ref[Int] = { val: 0 }
  let sub = el.on("click", fn(_e) { clicked.val += 1 })
  let ev = @Event.Event::new("click")
  ignore(el.as_event_target().dispatch_event(ev))
  assert_eq(clicked.val, 1)
  sub.cancel()
  assert_true(@Dom.Element::cast(el) is Some(_))
  // Inherited Node methods promoted onto Element + append_node
  let child = doc.create_element("span")
  child.set_text_content("child")
  let appended = el.append_node(child)
  assert_eq(appended.node_name(), "SPAN")
  assert_eq(el.child_nodes().length(), 1)

  // Element::set_cursor, set_style_property, bounding_rect_xywh, scroll_by_xy
  el.set_cursor("pointer")
  assert_eq(
    el.as_any().get_prop("style").call("getPropertyValue", [@JsRuntime.any("cursor")]).cast(),
    "pointer",
  )
  el.set_style_property("opacity", "0.5")
  assert_eq(
    el.as_any().get_prop("style").call("getPropertyValue", [@JsRuntime.any("opacity")]).cast(),
    "0.5",
  )
  el.set_style_property("opacity", "")
  assert_eq(
    el.as_any().get_prop("style").call("getPropertyValue", [@JsRuntime.any("opacity")]).cast(),
    "",
  )
  assert_eq(el.bounding_rect_xywh(), (10.0, 20.0, 200.0, 100.0))
  el.scroll_by_xy(12.5, 25.0)
  assert_eq(el.scroll_left(), 12.5)
  assert_eq(el.scroll_top(), 25.0)

  // Element::on_file_drop
  let drops : Array[(Array[String], Double, Double)] = []
  let drop_sub = el.on_file_drop(fn(files, x, y) {
    let names : Array[String] = []
    for f in files {
      names.push(f.name())
    }
    drops.push((names, x, y))
  })
  assert_true(drop_sub.is_active())
  let dragover_ev = @Event.Event::new("dragover", cancelable=true)
  ignore(el.as_event_target().dispatch_event(dragover_ev))
  assert_true(dragover_ev.default_prevented())
  let drop_ev = @Event.Event::new("drop", cancelable=true)
  drop_ev.as_any().set_prop("clientX", @JsRuntime.any(55.0))
  drop_ev.as_any().set_prop("clientY", @JsRuntime.any(80.0))
  let fake_file = @JsRuntime.from_entries([
    ("name", @JsRuntime.any("notes.md")),
    ("size", @JsRuntime.any(12)),
    ("type", @JsRuntime.any("text/markdown")),
  ])
  let file_list = @JsRuntime.from_entries([
    ("length", @JsRuntime.any(1)),
    ("0", fake_file),
  ])
  drop_ev.as_any().set_prop("dataTransfer", @JsRuntime.from_entries([("files", file_list)]))
  ignore(el.as_event_target().dispatch_event(drop_ev))
  assert_true(drop_ev.default_prevented())
  assert_eq(drops.length(), 1)
  assert_eq(drops[0], (["notes.md"], 45.0, 60.0))
  drop_sub.cancel()
  assert_false(drop_sub.is_active())
  ignore(el.as_event_target().dispatch_event(drop_ev))
  assert_eq(drops.length(), 1)

  uninstall_fake_dom()
}
