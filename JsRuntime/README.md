# JsRuntime

Hand-written JavaScript host runtime for `opraying/js`. Generated PascalCase packages sit on top of it.

This is the only hand-written package that may contain `extern "js"`.

| Piece | Role |
| --- | --- |
| `Any` | Opaque JS value (`%identity` casts) |
| `Nullable[T]` / `Nullish[T]` | `T \| null` and `T \| null \| undefined` (not MoonBit `T?`) |
| `Promise[T]` | Host promises; public APIs `wait()` inside `async fn` |
| `run_async` / `suspend` | Escape hatches for `%async.run` / `%async.suspend`. Prefer `async fn main` / `async test` and `Promise.wait` |
| `JsError` | Host throw → `raise JsError` (`try_sync` / `export_sync`) |
| JSON / objects | `new_object`, `from_entries`, `json_stringify` / `json_parse` |
| Timers / atob | `set_timeout` / `set_interval` / `atob` / `btoa` / `report_error` / `user_agent` |

See [AGENTS.md](../AGENTS.md) for handle rules and [JsTools/TRANSLATOR.md](../JsTools/TRANSLATOR.md) for what the generator is allowed to emit.
