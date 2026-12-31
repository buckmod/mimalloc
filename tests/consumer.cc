#include <mimalloc.h>
#include <cstdint>
#include <cstdlib>

int main() {
    void* p = mi_malloc_aligned(512, 64);
    if (!p || reinterpret_cast<std::uintptr_t>(p) % 64 != 0) return 1;
    mi_free(p);
    std::free(std::malloc(16));
    return mi_version() <= 0;
}
