# Build & generate

How to check and test the JS host runtime, regenerate bindings (once `JsTools` emits), and package consumer SDKs.

## Setup

```bash
direnv allow                  # optional: loads flake.nix toolchain
# later: ./scripts/fetch-metadata.sh
```

The default target is `js` (`moon.mod` `preferred_target`). Pass `--target js` anyway in scripts so a stray `MOON_TARGET` cannot silently switch backends.

## Forced recipes & measured timings

| # | Situation | Command | Measured wall (this machine) |
| --- | --- | --- | --- |
| R1 | Inner loop (one package) | `./scripts/js-build.sh generate <Pkg> --with-deps` then `./scripts/js-build.sh check` | **~0.23–0.29s** |
| R2 | Regenerate all 104 packages | `./scripts/js-build.sh generate -j 8` then `./scripts/js-build.sh check` | **~0.29s** stamp-hit / **~1.2s** `--force` |
| R3 | Whole-module 0-warning check (1 moon process) | `./scripts/js-build.sh check` | **~0.11s** warm (named subset: **~0.06s**) |
| R4 | Package tests (`JsRuntime`, `JsTools`, generated test pkgs) | `./scripts/js-build.sh test` (`--runtime node\|bun\|all`) | **~5.5s** (440+ tests) |
| R5 | Tree invariants (+ feature-guard lint) | `./scripts/check-tree.sh` (`./scripts/check-feature-guards.sh`) | ~0.3s (~0.4s) |
| R6 | PR gate (once, at the end): generate, tree, tests, check, examples, guards, API diff | `./scripts/ci.sh` | ~10s |
| R7 | Consumer SDK tarball | `./scripts/js-build.sh pack --check` | **~3.9s** (cold stage check) |
| R14 | Ignore emit stamps (`_cache/emit-stamps/`) | `./scripts/js-build.sh generate … --force` | **~0.23s** (1 pkg) / **~0.26s** (full) |
| R15 | Refresh package READMEs only | `moon run JsTools --target js -- --readmes` | — |

### Caches (`_cache/`, gitignored)

| Cache | Role | Bust when |
| --- | --- | --- |
| `_cache/emit-stamps/` | Skip unchanged packages during `generate` | Pass `--force` (R14) or bump emitter schema |

### Introspection & examples

```bash
moon run JsTools --target js -- --print-allowlist
moon run JsTools --target js -- --print-packages
./scripts/js-build.sh run --runtime all examples/hello
./scripts/js-build.sh run --runtime all examples/node_bun
./scripts/js-build.sh run --runtime bun path/to/script.mbt   # standalone .mbt ESM runner
./scripts/js-build.sh test --runtime all                     # Node + Bun via MOON_NODE_OVERRIDE
```

Executable examples (`examples/*`), `JsTools`, and `scripts/new-app.sh` emit ESM (`options(link: { "js": { "format": "esm" } })`). Built-in host modules (`node:*`, `bun:*`) load via `process.getBuiltinModule(...)` with `require(...)` fallback so generated code works in pure ESM.

## Shipping (Consumer Source SDK)

```bash
# Verify tree + 0-warning check + the .moonignore dry run (`moon package --list`:
# no JsTools/examples/metadata, every generated stub shipped)
./scripts/js-build.sh publish-check

# Public API vs the frozen 0.1.0 baseline (JsTools excluded)
./scripts/api-snapshot.sh diff

# Stage consumer tarball under _release/js-<ver>.tar.gz
./scripts/pack-sdk.sh --check

# Unpack tarball into a clean temp workspace and verify a consumer app without JsTools
./scripts/test-sdk-consumer.sh
```

`.moonignore` excludes `JsTools/`, `examples/`, `metadata/`, and `**/pkg.generated.mbti` while preserving `generated/**`. `JsRuntime` always ships. Generated stubs, the `<Pkg>/*.generated.mbt` symlinks and every `pkg.generated.mbti` are untracked in git (as in objc2/jni): a fresh clone runs `./scripts/fetch-metadata.sh` (~21s, network; `metadata/idl/` and `lib.es*.d.ts` are untracked too) and `./scripts/js-build.sh generate` before `check`. `ci.sh` step 0 does both; `generate` refuses to run with an empty `metadata/idl/` instead of silently skipping the WinterTC packages.