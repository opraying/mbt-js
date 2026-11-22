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
| R2 | Regenerate all 78 packages | `./scripts/js-build.sh generate -j 8` then `./scripts/js-build.sh check` | **~0.29s** stamp-hit / **~0.26s** `--force` |
| R3 | Whole-module 0-warning check (1 moon process) | `./scripts/js-build.sh check` | **~0.11s** warm (named subset: **~0.06s**) |
| R4 | Package tests (`JsRuntime`, `JsTools`, generated test pkgs) | `./scripts/js-build.sh test` | **~3.90s** (263 tests) |
| R5 | Tree invariants | `./scripts/check-tree.sh` | ~0.1s |
| R6 | PR gate (once, at the end) | `./scripts/ci.sh` | ~4.5s |
| R7 | Consumer SDK tarball | `./scripts/js-build.sh pack --check` | **~1.54s** |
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
./scripts/js-build.sh run examples/hello
```

## Shipping (Consumer Source SDK)

```bash
# Verify tree + 0-warning check
./scripts/js-build.sh publish-check

# Stage consumer tarball under _release/js-<ver>.tar.gz
./scripts/pack-sdk.sh --check

# Unpack tarball into a clean temp workspace and verify a consumer app without JsTools
./scripts/test-sdk-consumer.sh
```

`.moonignore` excludes `JsTools/`, `examples/`, `metadata/`, and `**/pkg.generated.mbti` while preserving `generated/**` once it exists. `JsRuntime` always ships.
