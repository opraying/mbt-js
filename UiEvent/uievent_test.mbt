///|
extern "js" fn install_fake_uievents() -> Unit =
  #| () => {
  #|   globalThis.__orig_UIEvent = globalThis.UIEvent;
  #|   globalThis.__orig_MouseEvent = globalThis.MouseEvent;
  #|   globalThis.__orig_KeyboardEvent = globalThis.KeyboardEvent;
  #|   class UIEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.detail = init.detail || 0; }
  #|   }
  #|   class MouseEvent extends UIEvent {
  #|     constructor(type, init = {}) {
  #|       super(type, init);
  #|       this.clientX = init.clientX || 0;
  #|       this.clientY = init.clientY || 0;
  #|       this.button = init.button || 0;
  #|     }
  #|   }
  #|   class KeyboardEvent extends UIEvent {
  #|     constructor(type, init = {}) {
  #|       super(type, init);
  #|       this.key = init.key || "";
  #|       this.code = init.code || "";
  #|       this.ctrlKey = !!init.ctrlKey;
  #|     }
  #|   }
  #|   globalThis.UIEvent = UIEvent;
  #|   globalThis.MouseEvent = MouseEvent;
  #|   globalThis.KeyboardEvent = KeyboardEvent;
  #| }

///|
extern "js" fn uninstall_fake_uievents() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_UIEvent === undefined) delete globalThis.UIEvent; else globalThis.UIEvent = globalThis.__orig_UIEvent;
  #|   if (globalThis.__orig_MouseEvent === undefined) delete globalThis.MouseEvent; else globalThis.MouseEvent = globalThis.__orig_MouseEvent;
  #|   if (globalThis.__orig_KeyboardEvent === undefined) delete globalThis.KeyboardEvent; else globalThis.KeyboardEvent = globalThis.__orig_KeyboardEvent;
  #|   delete globalThis.__orig_UIEvent;
  #|   delete globalThis.__orig_MouseEvent;
  #|   delete globalThis.__orig_KeyboardEvent;
  #| }

///|
test "UiEvent is_available guard and synthetic MouseEvent/KeyboardEvent" {
  if !@UiEvent.is_available() {
    let e = try {
      ignore(@UiEvent.MouseEvent::new("click"))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
  install_fake_uievents()
  assert_true(@UiEvent.is_available())
  let me = @UiEvent.MouseEvent::new(
    "click",
    client_x=42,
    client_y=84,
    bubbles=true,
  )
  assert_eq(me.client_x(), 42)
  assert_eq(me.client_y(), 84)
  assert_eq(me.as_event().type_(), "click")
  assert_true(@UiEvent.MouseEvent::cast(me.as_any()) is Some(_))
  let ke = @UiEvent.KeyboardEvent::new("keydown", key="Enter", ctrl_key=true)
  assert_eq(ke.key(), "Enter")
  assert_true(ke.ctrl_key())
  uninstall_fake_uievents()
}
