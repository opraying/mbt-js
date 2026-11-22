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
  #|     constructor(tag) { super(tag.toUpperCase()); this.tagName = tag.toUpperCase(); this._attrs = new Map(); this.classList = new DOMTokenList(); this.id = ""; }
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
  uninstall_fake_dom()
}
