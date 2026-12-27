// MakeDataExecutable and MPDataToCode, which have to reach the processor's caches.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>
#include <sys/mman.h>
#include <unistd.h>

/// Lets the processor run the instructions that a program wrote to memory.
void MakeDataExecutable(void *base, unsigned long length) {
    if (!base || !length) return;
    uintptr_t page = (uintptr_t)sysconf(_SC_PAGESIZE), start = (uintptr_t)base & ~(page - 1);
    mprotect((void *)start, (uintptr_t)base + length - start, PROT_READ | PROT_WRITE | PROT_EXEC);
    __builtin___clear_cache((char *)base, (char *)base + length);
}

/// The same for the tasks of Multiprocessing Services.
void MPDataToCode(void *address, unsigned long size) { MakeDataExecutable(address, size); }
#endif
