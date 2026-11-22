# Generator metadata

Vendored snapshots. Not part of the published module (see `.moonignore`).

| Path | Input | Phase |
| --- | --- | --- |
| `ecma/` | TypeScript `lib.es*.d.ts` (**not** `lib.dom.d.ts`) | 1 |
| `idl/` | WHATWG/W3C Web IDL from `w3c/webref` | 1 (filtered by `JsTools/allowlist.mbt`) |
| `node/` | `@types/node` | 2 |

`scripts/fetch-metadata.sh` will populate these. Until then the directory is a placeholder so the translator contract has a home.
