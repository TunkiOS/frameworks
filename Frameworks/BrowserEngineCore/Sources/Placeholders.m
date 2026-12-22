// Placeholder bodies for what BrowserEngineCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <BrowserEngineCore/BrowserEngineCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "BrowserEngineCore: %s is not implemented\n", name);
    abort();
}

#ifndef __x86_64__
void be_memory_inline_jit_restrict_rwx_to_rw_with_witness_impl(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
void be_memory_inline_jit_restrict_rwx_to_rx_with_witness_impl(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
int be_memory_inline_jit_restrict_with_witness_supported(void) { Stop(__func__); }
#endif
