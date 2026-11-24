#!/usr/bin/env bash
# Unified generate, check, test, build, run, publish-check, and pack CLI for mbt-js.
#
# Usage:
#   ./scripts/js-build.sh generate [Pkg ...] [--with-deps] [--force]
#   ./scripts/js-build.sh check [Pkg ...]
#   ./scripts/js-build.sh test [Pkg ...]
#   ./scripts/js-build.sh build <pkg_or_example>
#   ./scripts/js-build.sh run <pkg_or_example> [-- args...]
#   ./scripts/js-build.sh publish-check [Pkg ...]
#   ./scripts/js-build.sh extern-abi [path ...]
#   ./scripts/js-build.sh pack [--generate] [--check]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

TARGET="${MOON_TARGET:-js}"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/js-build.sh <command> [args...]

Commands:
  generate [Pkg ...] [--with-deps] [-j N|--jobs N] [--force]
                           Run JsTools IDL / lib.es* -> MoonBit generator.
  check [Pkg ...]          Run ONE `moon check --deny-warn --target js` (whole module or named Pkg ...).
  test [Pkg ...]           Run `moon test --target js` on packages (default: JsRuntime JsTools + test pkgs).
  build <path>             Run `moon build <path> --target js`.
  run <path> [-- args...]  Run `moon run <path> --target js`.
  publish-check [Pkg ...]  Verify tree + 0-warning check + extern ABI lint.
  extern-abi [path ...]    Run `node scripts/check-extern-abi.mjs` on repo or paths.
  pack [--generate] [--check] [-j N]
                           Stage consumer SDK tarball under _release/.
EOF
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
    PKGS=()
    for a in "$@"; do
      case "$a" in
        -h|--help) usage; exit 0 ;;
        *) PKGS+=("$(strip_pkg_prefix "$a")") ;;
      esac
    done
    if [[ ${#PKGS[@]} -eq 0 ]]; then
      while IFS= read -r line; do
        [[ -n "${line}" ]] || continue
        PKGS+=("${line}")
      done < <(host_test_packages)
    fi
    moon test --target "${TARGET}" "${PKGS[@]}"
    ;;
  build)
    moon build "$@" --target "${TARGET}"
    ;;
  run)
    moon run "$@" --target "${TARGET}"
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
  -h|--help|help)
    usage
    ;;
  *)
    echo "error: unknown command '${CMD}'" >&2
    usage >&2
    exit 1
    ;;
esac
