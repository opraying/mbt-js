# opraying/js

The JavaScript host for MoonBit. MoonBit compiles to JavaScript, and these packages call the APIs already on `globalThis`: a browser, Node, Deno, or Bun. This is not a native embedding of an engine. npm libraries are out of scope.

## Scripts

`./scripts/js-build.sh` is the entry point: `generate`, `check`, and `test`. `./scripts/ci.sh` is the full gate. `./scripts/new-app.sh` scaffolds an example. Commands and invariants are in `AGENTS.md`.

## Design

Bindings are generated from ECMA-262, the WinterTC minimum common web API, and web IDL snapshots. A hand-written runtime sits underneath: `Any`, `Nullable`, promises, and errors. A typed overlay sits next to a generated package when the raw signature is not the API an application should call.

## Example

`examples/hello` builds an object, reads it back, and waits on a promise. It runs with `moon run examples/hello --target js`:

```moonbit
async fn main {
  let obj = @JsRuntime.from_entries([
    ("platform", @JsRuntime.any("js")),
    ("runtime", @JsRuntime.any("host")),
  ])
  let j = @JsRuntime.json_stringify(obj) catch { e => abort("json: \{e}") }
  println("json=\{j}")
  let v : Int32 = @JsRuntime.Promise::resolve(7).wait() catch { _ => panic() }
  println("promise=\{v}")
}
```

`examples/node_bun` is the host-specific surface. `examples/showcase` and `examples/counter` are the DOM.

## What is included

ECMAScript built-ins, the WinterTC baseline, Node and Bun packages, and the browser DOM, canvas, and media packages. `Js` values that are `null` use `Nullable` and `Nullish`. They are not MoonBit `T?`.

## Hand-written sources

Most top-level ECMAScript/Web/Node/Bun directories are generated bindings linked from the [`generated/`](generated/) submodule (`opraying/mbt-generated`, branch `js`). Focus edits on the hand-written core and generator:

- [JsRuntime/](JsRuntime/) — JS host runtime: `Any`, `Nullable`/`Nullish`, promises, callbacks, bytes, and errors.
- [JsTools/](JsTools/) — ECMA/WebIDL/Node metadata parser and MoonBit binding generator.
- [scripts/](scripts/) — build/CI entry points ([`js-build.sh`](scripts/js-build.sh), [`abi.mjs`](scripts/abi.mjs), [`fetch-metadata.sh`](scripts/fetch-metadata.sh)).

## License

Apache-2.0. Copyright the opraying contributors.
