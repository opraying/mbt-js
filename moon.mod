// MoonBit bindings for the JavaScript host (ECMAScript + WinterTC / ECMA-429).
// MoonBit compiles to JS; this module talks to the host APIs (V8, Node, Deno,
// Bun, browsers). It does not embed an engine in a native process.
//
// Shipping: BUILD.md ("Shipping"). Packaging filter: .moonignore.

name = "opraying/js"

version = "0.1.6"

repository = "https://github.com/opraying/mbt-js"

readme = "README.md"

license = "Apache-2.0"

keywords = [ "javascript", "js", "ffi", "wintercg", "moonbit" ]

preferred_target = "js"

supported_targets = "js"

description = "JavaScript host bindings for MoonBit (ECMAScript + Minimum Common Web API)"

import {
  "moonbitlang/async@0.22.10",
}
