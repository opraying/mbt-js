///|
/// ESM-first module loading and host runtime detection helpers.

///|
extern "js" fn ffi_import_module(specifier : String) -> Promise[Any] =
  #| (specifier) => import(specifier)

///|
/// Dynamically load an ESM (or CJS-interoperable) module via `import(specifier)`.
/// Module load / evaluation failures raise `JsError`.
pub async fn import_module(specifier : String) -> Any raise JsError {
  ffi_import_module(specifier).wait()
}

///|
extern "js" fn ffi_builtin_module(specifier : String) -> Any =
  #| (specifier) => {
  #|   try {
  #|     if (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function") {
  #|       return process.getBuiltinModule(specifier);
  #|     }
  #|     if (typeof require === "function") {
  #|       return require(specifier);
  #|     }
  #|     return undefined;
  #|   } catch (_) {
  #|     return undefined;
  #|   }
  #| }

///|
/// Synchronously look up a built-in host module (e.g. `"node:fs"`, `"bun:sqlite"`)
/// via `process.getBuiltinModule(specifier)` (falling back to `require` when absent),
/// returning `None` if the module does not exist on the current host. Works in pure ESM.
pub fn builtin_module(specifier : String) -> Any? {
  identity_option(ffi_builtin_module(specifier))
}

///|
/// Whether the current host is Bun (`typeof Bun === "object" && Bun !== null && typeof Bun.version === "string"`).
pub extern "js" fn is_bun() -> Bool =
  #| () => typeof Bun === "object" && Bun !== null && typeof Bun.version === "string"

///|
/// Whether the current host exposes Node.js compatibility (`process.versions.node`).
pub extern "js" fn is_node() -> Bool =
  #| () => typeof process === "object" && process !== null && !!(process.versions && process.versions.node)

///|
/// Whether the current host is Deno (`typeof Deno === "object" && Deno !== null`).
pub extern "js" fn is_deno() -> Bool =
  #| () => typeof Deno === "object" && Deno !== null

///|
/// Short host runtime identifier: `"bun"`, `"deno"`, `"node"`, `"browser"`, or `"js"`.
pub extern "js" fn runtime_name() -> String =
  #| () => {
  #|   if (typeof Bun === "object" && Bun !== null && typeof Bun.version === "string") return "bun";
  #|   if (typeof Deno === "object" && Deno !== null) return "deno";
  #|   if (typeof process === "object" && process !== null && !!(process.versions && process.versions.node)) return "node";
  #|   if (typeof window === "object" || typeof DedicatedWorkerGlobalScope === "function") return "browser";
  #|   return "js";
  #| }

///|
extern "js" fn ffi_resolve_module(specifier : String, parent : Any) -> String =
  #| (specifier, parent) => {
  #|   const getBuiltin = typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule.bind(process) : null;
  #|   const isBunHost = typeof Bun === "object" && Bun !== null && typeof Bun.version === "string";
  #|   if (isBunHost && typeof Bun.resolveSync === "function") {
  #|     if (specifier.startsWith("bun:") || specifier.startsWith("node:")) return specifier;
  #|     let root = Bun.cwd;
  #|     if (typeof parent === "string" && parent !== "") {
  #|       const fs = getBuiltin ? getBuiltin("node:fs") : null;
  #|       const path = getBuiltin ? getBuiltin("node:path") : null;
  #|       const p = parent.startsWith("file:") ? Bun.fileURLToPath(parent) : (path ? path.resolve(parent) : parent);
  #|       let isFile = false;
  #|       if (parent.startsWith("file:")) {
  #|         isFile = true;
  #|       } else if (fs && path) {
  #|         try {
  #|           isFile = fs.statSync(p).isFile();
  #|         } catch (_) {
  #|           isFile = !parent.endsWith("/") && !parent.endsWith("\\") && path.extname(p) !== "";
  #|         }
  #|       }
  #|       root = isFile && path ? path.dirname(p) : p;
  #|     }
  #|     const resolved = Bun.resolveSync(specifier, root);
  #|     return resolved.startsWith("bun:") || resolved.startsWith("node:") ? resolved : Bun.pathToFileURL(resolved).href;
  #|   }
  #|   if (getBuiltin) {
  #|     const mod = getBuiltin("node:module");
  #|     const url = getBuiltin("node:url");
  #|     const path = getBuiltin("node:path");
  #|     const fs = getBuiltin("node:fs");
  #|     if (mod && url && path) {
  #|       if (typeof mod.isBuiltin === "function" && mod.isBuiltin(specifier)) {
  #|         return specifier.startsWith("node:") ? specifier : "node:" + specifier;
  #|       }
  #|       let baseUrl;
  #|       if (typeof parent === "string" && parent !== "") {
  #|         if (parent.startsWith("file:")) {
  #|           baseUrl = parent;
  #|         } else {
  #|           const abs = path.resolve(parent);
  #|           let isDir = false;
  #|           if (fs) {
  #|             try {
  #|               isDir = fs.statSync(abs).isDirectory();
  #|             } catch (_) {
  #|               isDir = parent.endsWith("/") || parent.endsWith("\\") || path.extname(abs) === "";
  #|             }
  #|           } else {
  #|             isDir = parent.endsWith("/") || parent.endsWith("\\") || path.extname(abs) === "";
  #|           }
  #|           baseUrl = url.pathToFileURL(isDir ? path.join(abs, "__mbt_resolve__.mjs") : abs).href;
  #|         }
  #|       } else {
  #|         baseUrl = url.pathToFileURL(path.resolve(process.cwd(), "__mbt_resolve__.mjs")).href;
  #|       }
  #|       const resolved = mod.createRequire(baseUrl).resolve(specifier);
  #|       return resolved.startsWith("node:") ? resolved : url.pathToFileURL(resolved).href;
  #|     }
  #|   }
  #|   throw new Error("Module resolution is unavailable on this JS host");
  #| }

///|
/// Resolve a module `specifier` (relative path, package specifier, or built-in
/// like `"node:fs"` / `"bun:sqlite"`) from `parent` (a `file://` URL or
/// directory path, defaulting to the current working directory) without loading
/// it, returning a resolved URL/built-in specifier suitable for `import_module`.
pub fn resolve_module(
  specifier : String,
  parent? : String,
) -> String raise JsError {
  from_any(
    try_sync(fn() {
      any(ffi_resolve_module(specifier, from_option_undef(parent)))
    }),
  )
}
