# js (`mbt-js`)

MoonBit bindings for the JavaScript host (`opraying/js`, `js` target). Binds `globalThis` APIs across browsers, Node, Deno, and Bun (ECMA-262 + WinterTC + Web IDL). Does not embed a JS engine natively and does not bind npm libraries.

## Layout

| Path | Role |
| --- | --- |
| `JsRuntime/` | Hand-written MoonBit runtime: `Any`, `Nullable`/`Nullish`, `Promise`, `JsError`, async kit, `Subscription`, timers, ESM helpers (**only** hand-written `extern "js"`) |
| `JsTools/` | Allowlist + ESM translator CLI (`JsTools/TRANSLATOR.md`) |
| `Json/`, `Fetch/`, `Url/`, `NodeFs/`, `Bun/`, `Dom/`, `Canvas/`, `WebGPU/`, ... | 104 generated PascalCase packages (`<Pkg>/*.generated.mbt` symlinks + optional hand-written `<Pkg>/typed.mbt`) |
| `generated/` | `opraying/mbt-generated` submodule (branch `js`); `<Pkg>/*.generated.mbt` are tracked relative symlinks |
| `metadata/` | Vendored ECMA/WebIDL/Node metadata snapshots (`scripts/fetch-metadata.sh`, gitignored except `.ir.json` seeds) |
| `scripts/` | `js-build.sh`, `ci.sh`, `check-tree.sh`, `check-feature-guards.sh`, `check-extern-abi.mjs`, `pack-sdk.sh`, `test-sdk-consumer.sh`, `api-snapshot.sh`, `new-app.sh` |
| `examples/` | `hello/`, `counter/`, `showcase/`, `habits/`, `node_bun/` |
| `BUILD.md`, `README.md` | Build/generate cookbook and human introduction |

## Invariants

- **Generated bindings & package READMEs**: Stubs live in the `generated/` submodule (`opraying/mbt-generated`, branch `js`) and are linked as tracked `<Pkg>/*.generated.mbt` symlinks. Never hand-edit `generated/` or `<Pkg>/README.md`; after regenerating, commit inside `generated/` and bump the submodule pointer. `JsTools` must never overwrite `<Pkg>/typed.mbt` or `*_test.mbt`.
- **JS `#external` handle rule**: Use `#external pub type` for every opaque JS object (never `pub(all) struct T {}`, which is zero-sized and drops to `undefined` on JS). Do **not** copy native Perceus rules (GIL, `keep_alive`, `moonbit_make_external_object`) here.
- **JS nullability, arrays & naming**: `T?` is not JS `null` — use `Nullable[T]` (`null`) and `Nullish[T]` (`null | undefined`). `extern "js"` takes `FixedArray[T]`, not `Array[T]`. Public names are `snake_case` (never MDN camelCase). App packages never write `extern "js"`.
- **Scope boundaries**: One module for all JS hosts (do not split browser/node modules); no npm library bindings; no `lib.dom.d.ts` input (use curated `w3c/webref` under `metadata/idl/`); no `preferred_target = "native"` or `prebuild.py` linker flags; no runtime dep on `mizchi/js`.
- **Single-process checking & loop bans**: Always run `./scripts/js-build.sh check` (one `moon check --deny-warn --target js` process). Never loop `for p in ...; moon check "$p"` or `generate "$p"`, never wrap in `direnv exec`, never `rm -rf _build` / `_cache`, and never run `ci.sh` per file save.
- **No machine-local paths or credentials**: Resolve tools via `PATH` and env vars (`MOON_HOME`, `API_BASELINE_DIR`).

## Forced Recipes

| # | Situation | Command (from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Inner loop: one package after translator / allowlist edit | `./scripts/js-build.sh generate <Pkg> --with-deps` then `./scripts/js-build.sh check` | `for p in ...; generate $p`; `ci.sh` |
| R2 | Emitter schema bump or regenerate everything | `./scripts/js-build.sh generate -j 8` then `./scripts/js-build.sh check` | per-package generate; `rm -rf _cache` unless schema changed |
| R3 | Whole-module 0-warning check after `.mbt` edit | `./scripts/js-build.sh check` | per-package `moon check` loop; `ci.sh` |
| R4 | Package unit tests (`JsRuntime`, `JsTools`, generated test pkgs) | `./scripts/js-build.sh test` | — |
| R5 | Tree / symlink / import / feature-guard invariants | `./scripts/check-tree.sh` (+ `./scripts/check-feature-guards.sh`) | — |
| R6 | PR / release gate (**once** at end) | `./scripts/ci.sh` | `ci.sh` per save |
| R7 | Consumer SDK tarball | `./scripts/js-build.sh pack --check` | packing without `--check` |
| R8 | Public API diff vs baseline | `./scripts/api-snapshot.sh diff` (after `check`) | — |
| R14 | Ignore generate stamps (`_cache/emit-stamps/`) | `./scripts/js-build.sh generate ... --force` | deleting `_cache/` first |
| R15 | README-only refresh | `moon run JsTools --target js -- --readmes` | full generate |

## Guardrails

- **Write-if-changed**: `JsTools` only writes `generated/<Pkg>/*`, `moon.pkg`, or `<Pkg>/README.md` when content differs, and checks `readlink` before touching `<Pkg>/*.generated.*` symlinks so warm `moon check` (~0.11s) stays incremental.
- **moonfmt is canonical**: `js-build.sh generate` ends with `scripts/check-fmt.sh write`, so `generated/**/*.generated.mbt` and every `moon.pkg` it rewrites are moonfmt output; `check-fmt.sh` (CI step 1d) checks them too.
- **Emit stamps**: `scripts/js-build.sh generate` runs `JsTools` in one `moon run --target js` process with `_cache/emit-stamps/`; pass `--force` (`R14`) instead of deleting `_cache/`.
- **Regression check**: After editing `scripts/{js-build,ci,pack-sdk}.sh` or `JsTools/`, run `../../mbt-platforms/verify-script-ux.sh` and `../../mbt-platforms/bench-platforms.py --only js --compare ../../mbt-platforms/.bench/after-opt.json`.

## Workspace, Temp Artifacts & Release

- **Shared external workspace (`mbt-workspace`)**: Develop, check, and test this repo as a member of the shared external workspace (`source "$HOME/.cache/mbt/workspaces/core/env.sh"`, initialized via `mbt-workspace ws init`) so all 32 `opraying/*` modules and consumers share one external `_build/` + `ccache`. Do not create or commit in-repo `_build/`, `.mooncakes/`, or `moon.work` (`mbt-workspace ws hygiene` enforces zero in-repo build artifacts); committed `moon.mod` keeps registry version pins only (never `path =` or machine-local paths).
- **Project-local temp & verification artifacts (`scratchpad/`)**: Place all agent-generated temporary files, verification logs, screenshots, recordings, and one-off scripts inside this repo's gitignored & `.moonignore`d `scratchpad/` directory — **never** write to `/tmp`, `$TMPDIR`, or `$HOME`. Never import from or commit `scratchpad/`.
- **Zero-bump daily dev & milestone releases**: Do **not** manually bump `version` in `moon.mod`, edit `pub fn version()`, tag `v*`, or run `moon publish` after edits. Use Conventional Commits (`feat:`, `fix:`, `feat!:` / `BREAKING CHANGE:` for public API removals or signature changes, `docs:`/`test:`/`chore:` for non-release commits) and keep `pkg.generated.mbti` synced (`moon info`). Versioning (`0.x`: breaking → minor, feat/fix → patch), `CHANGELOG.md`, downstream `moon work sync` pins, isolated `MOON_WORK=off` registry gate + `ci package-audit`, consumer acceptance (`holt`, `verx-studio`, `design-studio`), and publishing are automated at milestones via `mbt-workspace` (`milestone plan` → `milestone run` → `milestone remote`; see `mbt-workspace/RELEASE_FLOW.md`).

## Platform Notes

- **Multi-runtime extras**: `./scripts/js-build.sh run --runtime all examples/node_bun`, `./scripts/js-build.sh test --runtime bun`, `moon run JsTools --target js -- --print-allowlist|--print-packages`.
