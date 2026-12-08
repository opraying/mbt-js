#!/usr/bin/env bash
# Unified generate, check, test, build, run, publish-check, and pack CLI for mbt-js.
#
# Usage:
#   ./scripts/js-build.sh generate [Pkg ...] [--with-deps] [--force]
#   ./scripts/js-build.sh check [Pkg ...]
#   ./scripts/js-build.sh test [Pkg ...] [--runtime node|bun|all]
#   ./scripts/js-build.sh build <pkg_or_example>
#   ./scripts/js-build.sh run [--runtime node|bun|all] <pkg_or_file.mbt> [-- args...]
#   ./scripts/js-build.sh publish-check [Pkg ...]
#   ./scripts/js-build.sh extern-abi [path ...]
#   ./scripts/js-build.sh pack [--generate] [--check]
set -euo pipefail

CALLER_PWD="$(pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

TARGET="${MOON_TARGET:-js}"
DEFAULT_RUNTIME="${JS_RUNTIME:-node}"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/js-build.sh <command> [args...]

Commands:
  generate [Pkg ...] [--with-deps] [-j N|--jobs N] [--force]
                           Run JsTools IDL / lib.es* -> MoonBit generator.
  check [Pkg ...]          Run ONE `moon check --deny-warn --target js` (whole module or named Pkg ...).
  test [Pkg ...] [--runtime node|bun|all]
                           Run `moon test --target js` on packages (default: JsRuntime JsTools + test pkgs).
  build <path>             Run `moon build <path> --target js`.
  run [--runtime node|bun|all] <path|file.mbt|file.mbtx> [-- args...]
                           Run a package, `.mbtx` script, or standalone `.mbt` file (ESM).
  publish-check [Pkg ...]  Verify tree + 0-warning check + extern ABI lint.
  extern-abi [path ...]    Run `node scripts/check-extern-abi.mjs` on repo or paths.
  pack [--generate] [--check] [-j N]
                           Stage consumer SDK tarball under _release/.
EOF
}

run_with_runtime() {
  local rt="$1"
  shift
  case "${rt}" in
    node)
      "$@"
      ;;
    bun)
      local bun_bin
      bun_bin="$(command -v bun 2>/dev/null || echo "")"
      if [[ -z "${bun_bin}" ]]; then
        echo "error: bun executable not found on PATH" >&2
        exit 1
      fi
      MOON_NODE_OVERRIDE="${bun_bin}" "$@"
      ;;
    *)
      echo "error: unknown runtime '${rt}' (expected node, bun, or all)" >&2
      exit 1
      ;;
  esac
}

run_for_runtimes() {
  local rt="$1"
  shift
  case "${rt}" in
    node|bun)
      run_with_runtime "${rt}" "$@"
      ;;
    all)
      echo "==> runtime: node"
      run_with_runtime node "$@"
      echo "==> runtime: bun"
      run_with_runtime bun "$@"
      ;;
    *)
      echo "error: unknown runtime '${rt}' (expected node, bun, or all)" >&2
      exit 1
      ;;
  esac
}

prepare_standalone_mbt() {
  local src_file="$1"
  python3 - "${REPO_ROOT}" "${src_file}" <<'PY'
import hashlib, os, re, sys

repo_root = os.path.abspath(sys.argv[1])
src_file = os.path.realpath(sys.argv[2])
with open(src_file, "r", encoding="utf-8") as f:
    src = f.read()

with open(os.path.join(repo_root, "moon.mod"), "r", encoding="utf-8") as f:
    mod_txt = f.read()
m_ver = re.search(r'version\s*=\s*"([^"]+)"', mod_txt)
js_ver = m_ver.group(1) if m_ver else "0.1.3"

# Strip // comments, #| lines, and "..." strings (preserving \{...} interpolations) before scanning @Pkg. refs.
cleaned_lines = []
for line in src.splitlines():
    st = line.lstrip()
    if st.startswith("//") or st.startswith("#|") or st.startswith("$|"):
        continue
    out = []
    i, n, in_str, interp_stack = 0, len(line), False, []
    while i < n:
        c = line[i]
        if in_str:
            if c == "\\" and i + 1 < n:
                if line[i + 1] == "{":
                    interp_stack.append(1)
                    in_str = False
                    out.append(" ")
                    i += 2
                    continue
                i += 2
                continue
            if c == '"':
                in_str = False
                out.append(" ")
                i += 1
                continue
            i += 1
            continue
        if c == "/" and i + 1 < n and line[i + 1] == "/":
            break
        if c == '"':
            in_str = True
            out.append(" ")
            i += 1
            continue
        if interp_stack:
            if c == "{":
                interp_stack[-1] += 1
            elif c == "}":
                interp_stack[-1] -= 1
                if interp_stack[-1] == 0:
                    interp_stack.pop()
                    in_str = True
                    out.append(" ")
                    i += 1
                    continue
        out.append(c)
        i += 1
    cleaned_lines.append("".join(out))
cleaned = "\n".join(cleaned_lines)

refs = sorted(set(re.findall(r'(?<![A-Za-z0-9_])@([A-Za-z_][A-Za-z0-9_]*)\.', cleaned)))
imports = []
uses_async_pkg = False
for ref in refs:
    if ref == "env":
        imports.append("moonbitlang/core/env")
    elif ref == "async":
        uses_async_pkg = True
    elif os.path.isdir(os.path.join(repo_root, ref)) and os.path.isfile(os.path.join(repo_root, ref, "moon.pkg")):
        imports.append(f"opraying/js/{ref}")
# @async.* is the toolchain's moonbitlang/core/async (no module dep; it is
# experimental, so the generated moon.pkg acknowledges it below).
if uses_async_pkg and "moonbitlang/core/async" not in imports:
    imports.append("moonbitlang/core/async")

key = hashlib.sha256(src_file.encode("utf-8")).hexdigest()[:12]
work_dir = os.path.join(repo_root, "_build", "standalone", key)
app_dir = os.path.join(work_dir, "app")
os.makedirs(app_dir, exist_ok=True)

def write_if_changed(path, content):
    if os.path.isfile(path):
        with open(path, "r", encoding="utf-8") as f:
            if f.read() == content:
                return
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)

work_txt = 'members = [\n  "../../..",\n  "app",\n]\n'
mod_out = (
    'name = "standalone/app"\n'
    'version = "0.1.0"\n'
    'import {\n'
    f'  "opraying/js@{js_ver}",\n'
    '}\n'
    'preferred_target = "js"\n'
    'supported_targets = "js"\n'
)
imp_block = ""
if imports:
    imp_block = "import {\n" + "".join(f'  "{p}",\n' for p in imports) + "}\n\n"
pkg_out = (
    f"{imp_block}"
    'pkgtype(kind: "executable")\n\n'
    'supported_targets = "js"\n\n'
    'options(\n'
    '  link: {\n'
    '    "js": {\n'
    '      "format": "esm",\n'
    '    },\n'
    '  },\n'
    + ('  "allow-experimental-packages": [ "moonbitlang/core/async" ],\n' if uses_async_pkg else '')
    + ')\n'
)

write_if_changed(os.path.join(work_dir, "moon.work"), work_txt)
write_if_changed(os.path.join(app_dir, "moon.mod"), mod_out)
write_if_changed(os.path.join(app_dir, "moon.pkg"), pkg_out)
write_if_changed(os.path.join(app_dir, "main.mbt"), src)
print(app_dir)
PY
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

CMD="$1"
shift

strip_pkg_prefix() {
  local p="$1"
  p="${p#opraying/js/}"
  p="${p#js/}"
  echo "${p}"
}

host_test_packages() {
  {
    echo "JsRuntime"
    echo "JsTools"
    local f dir
    for f in */*_test.mbt; do
      [[ -f "${f}" ]] || continue
      dir="${f%%/*}"
      echo "${dir}"
    done
  } | awk '!seen[$0]++'
}

case "${CMD}" in
  generate)
    gen_args=()
    while [[ $# -gt 0 ]]; do
      case "$1" in
        -j|--jobs)
          if [[ $# -lt 2 ]]; then
            echo "error: $1 requires an integer" >&2
            exit 1
          fi
          # Accepted for CLI parity; JsTools currently runs in one process.
          shift 2
          ;;
        -j*|--jobs=*)
          shift
          ;;
        -h|--help)
          usage
          exit 0
          ;;
        --*)
          gen_args+=("$1")
          shift
          ;;
        *)
          gen_args+=("$(strip_pkg_prefix "$1")")
          shift
          ;;
      esac
    done
    # metadata/idl/ is untracked (like the Android SDK / Xcode headers for
    # jni / objc2); without it the WinterTC packages would be silently skipped.
    if ! compgen -G "metadata/idl/*.json" >/dev/null; then
      echo "error: metadata/idl/ is empty (fresh clone): run ./scripts/fetch-metadata.sh first" >&2
      exit 1
    fi
    moon run JsTools --target "${TARGET}" -- generate ${gen_args[@]+"${gen_args[@]}"}
    # moon is layout-sensitive: the formatter's output is the canonical form.
    # Normalise everything the generator wrote (moon.pkg files and
    # generated/**/*.generated.mbt) with moonfmt.
    ./scripts/check-fmt.sh write >/dev/null
    ;;
  check)
    PKGS=()
    for a in "$@"; do
      case "$a" in
        -h|--help) usage; exit 0 ;;
        *) PKGS+=("$(strip_pkg_prefix "$a")") ;;
      esac
    done
    if [[ ${#PKGS[@]} -eq 0 ]]; then
      moon check --deny-warn --target "${TARGET}"
    else
      moon check --deny-warn --target "${TARGET}" "${PKGS[@]}"
    fi
    ;;
  test)
    RT="${DEFAULT_RUNTIME}"
    PKGS=()
    while [[ $# -gt 0 ]]; do
      case "$1" in
        -h|--help) usage; exit 0 ;;
        --runtime)
          if [[ $# -lt 2 ]]; then
            echo "error: --runtime requires node, bun, or all" >&2
            exit 1
          fi
          RT="$2"
          shift 2
          ;;
        --runtime=*)
          RT="${1#--runtime=}"
          shift
          ;;
        *)
          PKGS+=("$(strip_pkg_prefix "$1")")
          shift
          ;;
      esac
    done
    if [[ ${#PKGS[@]} -eq 0 ]]; then
      while IFS= read -r line; do
        [[ -n "${line}" ]] || continue
        PKGS+=("${line}")
      done < <(host_test_packages)
    fi
    run_for_runtimes "${RT}" moon test --target "${TARGET}" "${PKGS[@]}"
    ;;
  build)
    moon build "$@" --target "${TARGET}"
    ;;
  run)
    RT="${DEFAULT_RUNTIME}"
    RUN_ARGS=()
    TARGET_ARG=""
    SEEN_DASH=0
    while [[ $# -gt 0 ]]; do
      if [[ "${SEEN_DASH}" -eq 1 ]]; then
        RUN_ARGS+=("$1")
        shift
        continue
      fi
      case "$1" in
        -h|--help) usage; exit 0 ;;
        --runtime)
          if [[ $# -lt 2 ]]; then
            echo "error: --runtime requires node, bun, or all" >&2
            exit 1
          fi
          RT="$2"
          shift 2
          ;;
        --runtime=*)
          RT="${1#--runtime=}"
          shift
          ;;
        --)
          SEEN_DASH=1
          RUN_ARGS+=("--")
          shift
          ;;
        -*)
          RUN_ARGS+=("$1")
          shift
          ;;
        *)
          if [[ -z "${TARGET_ARG}" ]]; then
            TARGET_ARG="$1"
          else
            RUN_ARGS+=("$1")
          fi
          shift
          ;;
      esac
    done
    if [[ -z "${TARGET_ARG}" ]]; then
      echo "error: run requires a package path, .mbtx script, or standalone .mbt file" >&2
      exit 1
    fi
    RESOLVED_ARG="${TARGET_ARG}"
    if [[ ! -e "${RESOLVED_ARG}" && -e "${CALLER_PWD}/${TARGET_ARG}" ]]; then
      RESOLVED_ARG="${CALLER_PWD}/${TARGET_ARG}"
    fi
    if [[ -f "${RESOLVED_ARG}" && "${RESOLVED_ARG}" == *.mbt ]]; then
      SRC_DIR="$(dirname "${RESOLVED_ARG}")"
      if [[ ! -f "${SRC_DIR}/moon.pkg" ]]; then
        APP_DIR="$(prepare_standalone_mbt "${RESOLVED_ARG}")"
        WORK_DIR="$(dirname "${APP_DIR}")"
        if ! build_out="$((cd "${APP_DIR}" && moon build . --target "${TARGET}") 2>&1)"; then
          printf '%s\n' "${build_out}" >&2
          exit 1
        fi
        BUILT_JS=""
        for cand in \
          "${WORK_DIR}/_build/${TARGET}/debug/build/standalone/app/app.js" \
          "${WORK_DIR}/_build/${TARGET}/debug/build/app.js" \
          "${WORK_DIR}/_build/${TARGET}/debug/build/app/app.js" \
          "${APP_DIR}/_build/${TARGET}/debug/build/standalone/app/app.js" \
          "${APP_DIR}/_build/${TARGET}/debug/build/app.js"; do
          if [[ -f "${cand}" ]]; then
            BUILT_JS="${cand}"
            break
          fi
        done
        if [[ -z "${BUILT_JS}" ]]; then
          echo "error: standalone build succeeded but JS entrypoint was not found under ${WORK_DIR}/_build" >&2
          exit 1
        fi
        PASS_ARGS=()
        if [[ ${#RUN_ARGS[@]} -gt 0 ]]; then
          if [[ "${RUN_ARGS[0]}" == "--" ]]; then
            PASS_ARGS=("${RUN_ARGS[@]:1}")
          else
            PASS_ARGS=("${RUN_ARGS[@]}")
          fi
        fi
        run_standalone_js() {
          local host_rt="$1"
          shift
          case "${host_rt}" in
            node)
              (cd "${CALLER_PWD}" && node --enable-source-maps "${BUILT_JS}" "$@")
              ;;
            bun)
              local bun_bin
              bun_bin="$(command -v bun 2>/dev/null || echo "")"
              if [[ -z "${bun_bin}" ]]; then
                echo "error: bun executable not found on PATH" >&2
                exit 1
              fi
              (cd "${CALLER_PWD}" && "${bun_bin}" "${BUILT_JS}" "$@")
              ;;
          esac
        }
        case "${RT}" in
          node|bun)
            run_standalone_js "${RT}" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}
            ;;
          all)
            echo "==> runtime: node"
            run_standalone_js node ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}
            echo "==> runtime: bun"
            run_standalone_js bun ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}
            ;;
          *)
            echo "error: unknown runtime '${RT}' (expected node, bun, or all)" >&2
            exit 1
            ;;
        esac
        exit 0
      fi
    fi
    run_for_runtimes "${RT}" moon run "${RESOLVED_ARG}" --target "${TARGET}" ${RUN_ARGS[@]+"${RUN_ARGS[@]}"}
    ;;
  publish-check)
    ./scripts/check-tree.sh
    node scripts/check-extern-abi.mjs
    "$0" check "$@"
    n_stubs="$(find generated -name '*.generated.mbt' 2>/dev/null | wc -l | tr -d ' ')"
    if [[ "${n_stubs}" -eq 0 ]]; then
      echo "error: no generated stubs (run ./scripts/js-build.sh generate)" >&2
      exit 1
    fi
    # .moonignore dry run: what `moon package` / `moon publish` would ship.
    # Own target dir: `moon package` runs its own check and would otherwise
    # invalidate the warm whole-module check cache in _build/.
    list="$(moon package --list --target-dir _build/publish-check 2>&1)"
    if grep -E '^(JsTools|examples|metadata)/' <<<"${list}" >&2; then
      echo "error: archive would ship generator / example / metadata files" >&2
      exit 1
    fi
    n_gen="$(awk '/^generated\//{n++} END{print n+0}' <<<"${list}")"
    if [[ "${n_gen}" -ne "${n_stubs}" ]]; then
      echo "error: archive ships ${n_gen} of ${n_stubs} generated stubs" >&2
      exit 1
    fi
    echo "publish-check: ok (${n_stubs} stubs, $(awk '/^[A-Za-z_.\/-]+$/{n++} END{print n+0}' <<<"${list}") files in the archive)"
    ;;
  extern-abi)
    node scripts/check-extern-abi.mjs "$@"
    ;;
  pack)
    ./scripts/pack-sdk.sh "$@"
    ;;
  fmt)
    ./scripts/check-fmt.sh write
    ;;
  fmt-check)
    ./scripts/check-fmt.sh check
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    echo "error: unknown command '${CMD}'" >&2
    usage >&2
    exit 1
    ;;
esac
