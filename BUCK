load("//tests:upstream.bzl", "SUITES")

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/microsoft/mimalloc/tar.gz/refs/tags/v3.7.3"],
    sha256 = "c588f4c202a6e009258125f163b4964a435aa2c9abc0f158de2a7c8d2682e684",
    strip_prefix = "mimalloc-3.7.3",
    type = "tar.gz",
    sub_targets = {
        "lib": ["src/static.c"],
        "include": ["include"],
        "src": ["src"],
        "test": ["test"],
    } | {"test_" + name: [path] for name, path in SUITES.items()},
    visibility = ["//tests:"],
)

prebuilt_cxx_library(
    name = "headers",
    header_only = True,
    header_dirs = [":source[include]"],
)

prebuilt_cxx_library(
    name = "implementation",
    header_only = True,
    header_dirs = [":source[src]"],
    visibility = ["//tests:"],
)

cxx_library(
    name = "mimalloc",
    srcs = [":source[lib]"],
    deps = [":implementation"],
    exported_deps = [":headers"],
    exported_linker_flags = ["-pthread", "-ldl"],
    linker_flags = ["-Wl,--as-needed", "-Wl,-z,defs"],
    soname = "libmimalloc.so.3",
    visibility = ["PUBLIC"],
)
