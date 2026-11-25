# js (`mbt-js`)

MoonBit bindings for the JavaScript host (`opraying/js`). MoonBit compiles **to JS**; this module binds `globalThis` APIs. It does not embed V8 or Node in a native process.

One module for every JS runtime that implements ECMA-262 + ECMA-429. Consumers import the packages they need (`Fetch` vs `NodeFs`). Do not split into `js_browser` / `js_node` moon modules.

Reference for FFI mechanics only: [mizchi/js.mbt](https://github.com/mizchi/js.mbt) `js_core` and `dev/examples/ffi_bestpractice.mbt.md`. Do not fork its surface, camelCase public API, `Any` escape hatches as the product, or `npm_typed`.

## Layout

| Path | Role |
| --- | --- |
| `JsRuntime/` | Hand-written MoonBit runtime: `Any`, `Nullable`/`Nullish`, `Promise`, `JsError`, async kit, `Subscription`, JSON, timers, ESM `import_module` / `builtin_module` / `resolve_module` / host detection. **Only** hand-written `extern "js"` |
| `JsTools/` | Allowlist + translator CLI (`moon run JsTools --target js -- …`). Emitter landed (ESM) |
| `Json/` `Fetch/` `Url/` `NodeFs/` `NodeSqlite/` `Bun/` `BunSqlite/` `Dom/` `Canvas/` `WebGPU/` … | Generated PascalCase packages (phase 1 + phase 2 Node/Bun/browser non-DOM + 16 phase 2 browser DOM/Web APIs). Appear after `generate` |
| `generated/<Pkg>/` | Translator output. Gitignored (as are the `<Pkg>/*.generated.mbt` symlinks and every `pkg.generated.mbti`, same as objc2/jni); shipped in consumer SDK tarballs via `.moonignore` |
| `<Pkg>/typed.mbt` | Hand-written covers over generated code (`Event`, `NodeEvents`, `Streams`, `Weak`); no `extern "js"` |
| `metadata/` | Vendored `lib.es*.d.ts` and Web IDL snapshots (gitignored once fetch exists) |
| `scripts/` | `js-build.sh`, `check-tree.sh`, `check-feature-guards.sh`, `ci.sh`, `pack-sdk.sh`, `test-sdk-consumer.sh`, `new-app.sh` (counter), `api-snapshot.sh` (baseline: `mbt-platforms/api-baselines/js/0.1.0`) |
| `examples/` | `hello/` (`JsRuntime` smoke), `counter/` (`--smoke`), `showcase/`, `habits/` (README snippets, compile-checked), `node_bun/` (Node + Bun ESM demo) |
| `BUILD.md` | Check, test, generate, packaging cookbook |
| `JsTools/TRANSLATOR.md` | Translator contract, allowlist, skip triage |

Boards, handoffs, and the port plan live in the coordinator workspace (`mbt-platforms/mbt-js/`), not in this repository.

## FFI & handle invariants

- **`#external pub type` for every opaque JS object.** Never `pub(all) struct T {}` — MoonBit treats that as zero-sized, the JS backend drops the value on return, and you get `undefined`. Prove a handle with a test that **returns** it from a function and reads a property.
- **`%identity` is unsound and zero-cost.** `any` / `cast` / `as_any` are the translator's job to get right. App code uses typed APIs.
- **`T?` is not JS `null`.** Fields that can be `null` are `Nullable[T]`; `null | undefined` is `Nullish[T]`. Read missing properties with `identity_option`.
- **`extern "js"` signatures use `FixedArray[T]`, not `Array[T]`** (warning 0020). Public wrappers may return `Array[T]`.
- **No GIL, no `keep_alive`, no `moonbit_make_external_object`.** Those are native Perceus rules. Do not copy them here.
- **No `objc_msgSend` analogue in app code.** App packages never write `extern "js"`. New host shapes go through `JsTools`.
- **Public names are `snake_case`.** Do not publish MDN camelCase methods (`createElement` -> `create_element`).

## Forced recipes (pick the closest row; do not invent moon loops)

| # | Situation | Command (run from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Inner loop: one package after a translator / allowlist edit | `./scripts/js-build.sh generate <Pkg> --with-deps` then `./scripts/js-build.sh check` | `for p in …; generate $p`; `ci.sh` |
| R2 | Emitter schema bump or regenerate everything | `./scripts/js-build.sh generate -j 8` then `./scripts/js-build.sh check` | per-package generate; `rm -rf _cache` unless schema changed |
| R3 | “Did I break types?” after a small MoonBit edit, no generate | `./scripts/js-build.sh check` | per-package `moon check` loop; whole `ci.sh` |
| R4 | Package unit tests (`JsRuntime`, `JsTools`, generated test pkgs) | `./scripts/js-build.sh test` | — |
| R5 | Tree / symlink / import invariants | `./scripts/check-tree.sh` (+ `./scripts/check-feature-guards.sh` after emitter edits) | — |
| R8 | Public API vs the 0.1.0 baseline | `./scripts/api-snapshot.sh diff` (after `check`) | diffing `pkg.generated.mbti` in git (untracked) |
| R6 | PR / release gate (**once**, at the end) | `./scripts/ci.sh` | `ci.sh` after every file save |
| R7 | Consumer SDK tarball | `./scripts/js-build.sh pack --check` | packing without `--check` when preparing a release |
| R14 | Ignore generate stamps (`_cache/emit-stamps/`) | `./scripts/js-build.sh generate … --force` | deleting `_cache/` as the first move |
| R15 | README-only refresh | `moon run JsTools --target js -- --readmes` | a full generate |

Platform extras: `moon run JsTools --target js -- --print-allowlist`, `moon run JsTools --target js -- --print-packages`, `./scripts/js-build.sh run --runtime all examples/node_bun`, `./scripts/js-build.sh test --runtime bun`, `./scripts/js-build.sh run --runtime bun path/to/file.mbt` (standalone `.mbt` ESM runner).

## Rules ("Do not", including loop bans)

- Do **not** loop `for p in …; moon check "$p"` or `for p in …; generate "$p"`. `js-build.sh check` is ONE `moon check --deny-warn --target js` process.
- Do **not** wrap commands in `direnv exec <repo>` when `.envrc` is already allowed, or `rm -rf _build` / `_cache` to “make sure”.
- Do **not** run `ci.sh` in a watch/save loop (run once at the end of a change).
- Do **not** hand-edit `generated/` or `<Pkg>/README.md` (always generated by `JsTools`).
- Do **not** add npm library bindings (React, Hono, Zod, …).
- Do **not** take `lib.dom.d.ts` as a generator input (browser DOM packages use curated `w3c/webref` `idlparsed` JSONs under `metadata/idl/`).
- Do **not** set `preferred_target = "native"` or add `scripts/prebuild.py` linker flags.
- Do **not** use `#external` rules from `mbt-objc2` / `mbt-jni` / `mbt-win32` / `mbt-linux` on JS handles — they are inverted here.
- Do **not** depend on `mizchi/js` at runtime. Patterns may be copied; the module is `opraying/js`.
- Do **not** overwrite hand-written `<Pkg>/typed.mbt` or `*_test.mbt`; `JsTools` only writes `generated/`, symlinks, `moon.pkg` (preserving `for "test"` blocks), and `<Pkg>/README.md`.

## Emitter & performance guardrails (ongoing development)

- **Write-if-changed & symlink preservation**: `JsTools` must only write `generated/<Pkg>/*`, `moon.pkg`, or `<Pkg>/README.md` when content differs, and must check `readlink` before touching `<Pkg>/*.generated.*` symlinks so warm `moon check` (~0.11s) stays incremental.
- **Emit stamps**: `scripts/js-build.sh generate` runs `JsTools` in one `moon run --target js` process with `_cache/emit-stamps/` enabled; keep emit stamps intact (pass `--force` instead of deleting `_cache/`).
- **Regression check**: After editing `scripts/{js-build,ci,pack-sdk}.sh` or `JsTools/` emitters/caches, run `../../mbt-platforms/verify-script-ux.sh` and `../../mbt-platforms/bench-platforms.py --only js --compare ../../mbt-platforms/.bench/after-opt.json`.
- **Integration sessions**: Follow R1–R15 strictly; keep machine-local paths/credentials out of this repo.