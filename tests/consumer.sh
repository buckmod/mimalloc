#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
cleanup() {
    (cd "$work" && ./buck2 kill) >/dev/null 2>&1 || true
    rm -rf "$work"
}
trap cleanup EXIT
mkdir -p "$work/vendor/port"
tar --exclude=.git --exclude=buck-out --exclude=.buckconfig.local -cf - . |
    tar -xf - -C "$work/vendor/port"
cp -r buck2 .buckconfig .buckconfig.d compilers.bzl toolchains tests/consumer.cc "$work/"
cd "$work"
cat > MODULE.bzl <<'MODULE'
module(
    "consumer",
    deps = {"dep": local("vendor/port", package = "buckmod/mimalloc")},
    dev_deps = {"cxx_rules": "buckmod/rules_cpp_toolchain@0.2.1"},
)
MODULE
cat > BUCK <<'BUCK'
[
    cxx_binary(
        name = style,
        srcs = ["consumer.cc"],
        deps = ["dep//:mimalloc"],
        link_style = style,
    )
    for style in ["static_pic", "shared"]
]
BUCK
./buck2 mod resolve
./buck2 mod check
./buck2 mod inspect dep --targets | grep -Fx 'dep//:mimalloc'
./buck2 targets dep//tests: > test-targets
test ! -s test-targets
unset LD_LIBRARY_PATH LD_PRELOAD
if [[ $# == 0 ]]; then set -- clang gcc; fi
for cc in "$@"; do
    args=(-j "${JOBS:-5}" -c "cxx.compiler=$cc")
    ./buck2 build //:static_pic //:shared "${args[@]}" --keep-going
    for style in static_pic shared; do
        exe=$(./buck2 build "//:$style" "${args[@]}" --show-full-simple-output)
        ldd "$exe" > "$style.ldd"
        resolved=$(awk '$1 == "libmimalloc.so.3" {print $3}' "$style.ldd")
        if [[ $style == shared && $resolved != "$work/buck-out/"* ]] ||
           [[ $style == static_pic && -n $resolved ]]; then
            cat "$style.ldd" >&2
            exit 1
        fi
        if [[ $style == shared ]]; then
            readelf -d "$resolved" > dynamic
            if grep -E 'NEEDED.*lib(stdc\+\+|c\+\+(abi)?)\.so' dynamic; then
                echo "The C library unexpectedly depends on a C++ runtime" >&2
                exit 1
            fi
            nm -D --defined-only "$resolved" > symbols
            if grep -E ' (malloc|calloc|realloc|free|_Znwm|_ZdlPv)(@.*)?$' symbols; then
                echo "The explicit allocator must leave process allocation alone" >&2
                exit 1
            fi
        fi
        "$exe"
        echo "Verified $cc $style"
    done
done
