SUITES = {
    "api": "test/test-api.c",
    "api-fill": "test/test-api-fill.c",
    "arena": "test/test-arena.c",
    "bitmap": "test/test-bitmap.c",
    "fork": "test/test-fork.c",
    "secure": "test/test-secure.c",
}

def register_tests():
    native.prebuilt_cxx_library(
        name = "fixtures",
        header_only = True,
        header_dirs = ["//:source[test]"],
    )
    for name in SUITES:
        native.cxx_test(
            name = name,
            srcs = ["//:source[test_" + name + "]"],
            deps = ["//:mimalloc", "//:implementation", ":fixtures"],
            link_style = "static_pic",
        )
