///|
/// Cross-realm Window helpers and deterministic virtual clock for
/// browser-backed execution realms (Holt ADR-5).

///|
/// Opaque handle to an installed deterministic virtual clock bound to a single
/// global / realm object.
#external
pub type VirtualClock

///|
/// Structural check for a Realm `Window` object across iframe boundaries,
/// where `iframe.contentWindow instanceof outerWindow.Window` is `false`.
pub extern "js" fn is_window_like(v : Any) -> Bool =
  #| (v) => {
  #|   try {
  #|     return (
  #|       v != null &&
  #|       typeof v === "object" &&
  #|       typeof v.document === "object" &&
  #|       v.document !== null &&
  #|       typeof v.eval === "function"
  #|     );
  #|   } catch (_) {
  #|     return false;
  #|   }
  #| }

///|
extern "js" fn ffi_realm_eval(win : Any, code : String) -> Any =
  #| (win, code) => win.eval(code)

///|
/// Evaluate `code` synchronously in `win`'s Realm via `win.eval(code)`.
/// Host throws become `JsError`.
pub fn realm_eval(win : Any, code : String) -> Any raise JsError {
  try_sync(fn() { ffi_realm_eval(win, code) })
}

///|
/// Safe property read on a Realm `Window` (`undefined` when `win` is nullish).
pub extern "js" fn realm_get(win : Any, key : String) -> Any =
  #| (win, key) => (win == null ? undefined : win[key])

///|
/// Safe property write on a Realm `Window` (no-op when `win` is nullish).
pub extern "js" fn realm_set(win : Any, key : String, val : Any) -> Unit =
  #| (win, key, val) => {
  #|   if (win != null) {
  #|     win[key] = val;
  #|   }
  #| }

///|
extern "js" fn ffi_install_virtual_clock_on(
  target_global : Any,
  start_ms : Double,
  frame_ms : Double,
) -> VirtualClock =
  #| (target, startMs, frameMs) => {
  #|   if (target == null || (typeof target !== "object" && typeof target !== "function")) {
  #|     throw new TypeError("install_virtual_clock_on requires an object target_global");
  #|   }
  #|   if (!Number.isFinite(startMs) || !Number.isFinite(frameMs) || frameMs < 0) {
  #|     throw new RangeError("install_virtual_clock_on requires finite start_ms and non-negative finite frame_ms");
  #|   }
  #|   const state = {
  #|     target,
  #|     now: startMs,
  #|     baseMs: startMs,
  #|     baseFrame: 0,
  #|     frame: 0,
  #|     frameMs,
  #|     nextId: 1,
  #|     queue: new Map(),
  #|     activeCancelled: null,
  #|     restored: false,
  #|     hadRaf: Object.hasOwn(target, "requestAnimationFrame"),
  #|     origRaf: target.requestAnimationFrame,
  #|     hadCaf: Object.hasOwn(target, "cancelAnimationFrame"),
  #|     origCaf: target.cancelAnimationFrame,
  #|     hadDate: Object.hasOwn(target, "Date"),
  #|     origDate: target.Date,
  #|     dateMode: "none",
  #|     dateObj: null,
  #|     hadDateNow: false,
  #|     origDateNow: undefined,
  #|     hadPerf: Object.hasOwn(target, "performance"),
  #|     origPerf: target.performance,
  #|     perfMode: "none",
  #|     perfObj: null,
  #|     hadPerfNow: false,
  #|     origPerfNow: undefined,
  #|   };
  #|   target.requestAnimationFrame = (cb) => {
  #|     if (typeof cb !== "function") {
  #|       throw new TypeError("requestAnimationFrame callback must be a function");
  #|     }
  #|     const id = state.nextId++;
  #|     state.queue.set(id, cb);
  #|     return id;
  #|   };
  #|   target.cancelAnimationFrame = (id) => {
  #|     const numId = Number(id);
  #|     state.queue.delete(numId);
  #|     if (state.activeCancelled !== null) {
  #|       state.activeCancelled.add(numId);
  #|     }
  #|   };
  #|   const existingDate = target.Date;
  #|   if (existingDate != null && (typeof existingDate === "object" || typeof existingDate === "function")) {
  #|     if (target !== globalThis && existingDate === globalThis.Date) {
  #|       state.dateMode = "replaced";
  #|       target.Date = new Proxy(existingDate, {
  #|         get(t, prop, receiver) {
  #|           if (prop === "now") return () => state.now;
  #|           return Reflect.get(t, prop, receiver);
  #|         },
  #|       });
  #|     } else {
  #|       state.dateMode = "patched";
  #|       state.dateObj = existingDate;
  #|       state.hadDateNow = Object.hasOwn(existingDate, "now");
  #|       state.origDateNow = existingDate.now;
  #|       existingDate.now = () => state.now;
  #|     }
  #|   } else {
  #|     state.dateMode = "replaced";
  #|     target.Date = { now: () => state.now };
  #|   }
  #|   const existingPerf = target.performance;
  #|   if (existingPerf != null && (typeof existingPerf === "object" || typeof existingPerf === "function")) {
  #|     if (target !== globalThis && existingPerf === globalThis.performance) {
  #|       state.perfMode = "replaced";
  #|       target.performance = new Proxy(existingPerf, {
  #|         get(t, prop) {
  #|           if (prop === "now") return () => state.now;
  #|           const val = Reflect.get(t, prop, t);
  #|           return typeof val === "function" ? val.bind(t) : val;
  #|         },
  #|       });
  #|     } else {
  #|       state.perfMode = "patched";
  #|       state.perfObj = existingPerf;
  #|       state.hadPerfNow = Object.hasOwn(existingPerf, "now");
  #|       state.origPerfNow = existingPerf.now;
  #|       existingPerf.now = () => state.now;
  #|     }
  #|   } else {
  #|     state.perfMode = "replaced";
  #|     target.performance = { now: () => state.now };
  #|   }
  #|   return state;
  #| }

///|
/// Install a deterministic virtual clock on `target_global`, overriding
/// `requestAnimationFrame`, `cancelAnimationFrame`, `Date.now`, and
/// `performance.now` strictly on `target_global`.
pub fn install_virtual_clock_on(
  target_global : Any,
  start_ms? : Double = 0.0,
  frame_ms? : Double = 1000.0 / 60.0,
) -> VirtualClock raise JsError {
  from_any(
    try_sync(fn() {
      as_any(ffi_install_virtual_clock_on(target_global, start_ms, frame_ms))
    }),
  )
}

///|
/// Current virtual clock timestamp in milliseconds.
pub extern "js" fn VirtualClock::now(self : VirtualClock) -> Double =
  #| (state) => state.now

///|
/// Number of frames stepped so far (starts at `0`).
pub extern "js" fn VirtualClock::frame(self : VirtualClock) -> Int =
  #| (state) => state.frame | 0

///|
/// Configured duration of one frame in milliseconds.
pub extern "js" fn VirtualClock::frame_ms(self : VirtualClock) -> Double =
  #| (state) => state.frameMs

///|
/// Number of currently queued `requestAnimationFrame` callbacks.
pub extern "js" fn VirtualClock::pending_count(self : VirtualClock) -> Int =
  #| (state) => state.queue.size | 0

///|
/// Override the current virtual timestamp in milliseconds; subsequent
/// `step_frames` advance relative to this timestamp.
pub extern "js" fn VirtualClock::set_now(
  self : VirtualClock,
  ms : Double,
) -> Unit =
  #| (state, ms) => {
  #|   state.now = ms;
  #|   state.baseMs = ms;
  #|   state.baseFrame = state.frame;
  #| }

///|
extern "js" fn ffi_virtual_clock_step_frames(
  state : VirtualClock,
  count : Int,
) -> Double =
  #| (state, count) => {
  #|   const n = count | 0;
  #|   if (n < 0) {
  #|     throw new RangeError("step_frames count must be non-negative");
  #|   }
  #|   for (let i = 0; i < n; i++) {
  #|     state.frame += 1;
  #|     state.now = state.baseMs + (state.frame - state.baseFrame) * state.frameMs;
  #|     const batch = Array.from(state.queue.entries());
  #|     state.queue.clear();
  #|     const cancelled = new Set();
  #|     state.activeCancelled = cancelled;
  #|     try {
  #|       for (const [id, cb] of batch) {
  #|         if (cancelled.has(id)) continue;
  #|         cb(state.now);
  #|       }
  #|     } finally {
  #|       state.activeCancelled = null;
  #|     }
  #|   }
  #|   return state.now;
  #| }

///|
/// Advance the virtual clock by `count` frames (default `1`) and invoke the
/// `requestAnimationFrame` callbacks queued before each frame in FIFO order.
/// Callbacks scheduled during a frame run on the next frame.
pub fn VirtualClock::step_frames(
  self : VirtualClock,
  count? : Int = 1,
) -> Double raise JsError {
  from_any(
    try_sync(fn() { any(ffi_virtual_clock_step_frames(self, count)) }),
  )
}

///|
/// Idempotently restore the original `requestAnimationFrame`,
/// `cancelAnimationFrame`, `Date.now`, and `performance.now` on `target_global`.
pub extern "js" fn VirtualClock::restore(self : VirtualClock) -> Unit =
  #| (state) => {
  #|   if (state.restored) return;
  #|   state.restored = true;
  #|   const target = state.target;
  #|   if (state.hadRaf) {
  #|     target.requestAnimationFrame = state.origRaf;
  #|   } else {
  #|     delete target.requestAnimationFrame;
  #|   }
  #|   if (state.hadCaf) {
  #|     target.cancelAnimationFrame = state.origCaf;
  #|   } else {
  #|     delete target.cancelAnimationFrame;
  #|   }
  #|   if (state.dateMode === "replaced") {
  #|     if (state.hadDate) {
  #|       target.Date = state.origDate;
  #|     } else {
  #|       delete target.Date;
  #|     }
  #|   } else if (state.dateMode === "patched" && state.dateObj !== null) {
  #|     if (state.hadDateNow) {
  #|       state.dateObj.now = state.origDateNow;
  #|     } else {
  #|       delete state.dateObj.now;
  #|     }
  #|   }
  #|   if (state.perfMode === "replaced") {
  #|     if (state.hadPerf) {
  #|       target.performance = state.origPerf;
  #|     } else {
  #|       delete target.performance;
  #|     }
  #|   } else if (state.perfMode === "patched" && state.perfObj !== null) {
  #|     if (state.hadPerfNow) {
  #|       state.perfObj.now = state.origPerfNow;
  #|     } else {
  #|       delete state.perfObj.now;
  #|     }
  #|   }
  #| }
