# mimalloc for Buckmod

Build [mimalloc 3.7.3](https://github.com/microsoft/mimalloc/tree/v3.7.3) on Linux x86-64
with the consuming project's toolchain. Buck2 fetches the upstream
archive and verifies its SHA-256 digest.

Use `mi_malloc` and `mi_free` together. The target builds the upstream
`src/static.c` amalgamation with the explicit `mi_` API. The application
retains its existing `malloc` and C++ allocation operators.

## Use the library

Add the package from the official Registry in a
[Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter) workspace.

```sh
./buckmod add buckmod/mimalloc@3.7.3.1 --yes
./buck2 mod check
./buck2 mod inspect mimalloc --targets
```

For a local checkout at `vendor/mimalloc`, use
`./buckmod add buckmod/mimalloc --path vendor/mimalloc --yes` instead.

Include `<mimalloc.h>` and declare the dependency in your BUCK target.

```python
deps = ["mimalloc//:mimalloc"]
```

## Verify the port

Install binutils and DotSlash. The standalone test workspace uses
Clang with libc++ and LLD or GCC with libstdc++ under `/usr`.

```sh
./buck2 mod check
for cc in clang gcc; do
    ./buck2 test //tests: -c cxx.compiler="$cc" -j 4 -- --timeout 900
done
tests/consumer.sh clang gcc
```

The upstream suites cover the public API, fill patterns, arenas, bitmaps,
fork handling and security checks. The security suite skips checks that
require optional guard pages or sealed process data. The consumer checks
aligned allocation and release.

[The test definitions](tests/upstream.bzl) register only in the root
workspace. [The consumer test](tests/consumer.sh) loads the port through
a local dependency, runs both static PIC and shared executables, and
checks that the dynamic loader resolves the library under `buck-out`.
