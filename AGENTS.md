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
## Workspace & Temporary Files

- **Shared workspace**: Build/test via `source "$HOME/.cache/mbt/workspaces/core/env.sh"` (one shared `_build/` + `ccache`). Never leave in-repo `_build/`, `.mooncakes/`, or `moon.work` (`mbt-workspace ws hygiene --clean`), and keep registry pins only in `moon.mod`.
- **Temp files (`scratchpad/`)**: Put all agent temp files, logs, screenshots, and probes in `scratchpad/` (gitignored & `.moonignore`d) — never `/tmp`, `$TMPDIR`, or `$HOME`. Never commit or import it.
- **Ephemeral workspaces (exception, must expire)**: A non-core workspace is allowed ONLY for an isolated branch override, a custom member subset absent from core, or parallel-session isolation. It MUST be named with task + date (`$HOME/.cache/mbt/workspaces/<task>-<MMDD>` or `scratchpad/<task>-ws-<MMDD>`) and MUST be deleted at task end. Backstop collector: `mbt-workspace ws gc --clean` (default expiry 48h; `core` and `proofs/` are never collected). Unnamed or undated workspaces are garbage by definition.
- **Task-end cleanup contract (proof-only retention)**: A task is NOT done until cleanup runs. Delete every build workspace/directory you created (cache workspaces, trial `*-ws` dirs, in-repo `_build/`, introduced `node_modules/`/`target/`), then run `mbt-workspace ws hygiene --clean`. Retain ONLY acceptance/handoff proof under `scratchpad/proofs/<MMDD>-<task>/`: screenshots of finished pages, trimmed logs for failures/blockers, and a short report — enough for a human to verify the result and continue the work. Limits per proof dir: at most 20 files and 100 MB total (one representative screenshot per page; tail logs and redact secrets). Everything else left in `scratchpad/` becomes garbage. The final reply MUST carry a cleanup line — `Cleanup: deleted <dirs>; proofs retained at <path> (<n> files, <size>)` — no cleanup line means the task is incomplete.
- **Recovery**: Missing/moved repo → re-run `mbt-workspace ws init ...`; isolated branch build → `mbt-workspace ws init --workspace-dir "$HOME/.cache/mbt/workspaces/<branch>" --override <mod>=<dir>`.

## Development & Release Workflow

- **Daily loop**: Load workspace env → edit across repos → run checks/tests → sync `pkg.generated.mbti` (`moon info`) → commit with Conventional Commits (`feat:`, `fix:`, `feat!:`/`BREAKING CHANGE:` for public API changes, `docs:`/`test:`/`chore:` for non-release changes).
- **No manual versioning**: Never bump `moon.mod` `version`, tag `v*`, or run `moon publish` manually; keep `.moonignore` / `.mbtx` prebuilds clean (`mbt-workspace ci package-audit`).
- **Milestones**: Versioning, `CHANGELOG.md`, `moon work sync` pins, `MOON_WORK=off` gating, consumer acceptance, and publishing are automated in `mbt-workspace` (`milestone plan` → `run` → `remote`; see `mbt-workspace/RELEASE_FLOW.md`).

## Platform Notes

- **Multi-runtime extras**: `./scripts/js-build.sh run --runtime all examples/node_bun`, `./scripts/js-build.sh test --runtime bun`, `moon run JsTools --target js -- --print-allowlist|--print-packages`.
