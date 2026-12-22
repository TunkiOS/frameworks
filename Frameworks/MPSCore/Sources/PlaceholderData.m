// The constants MPSCore exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MPSCore/MPSCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

const MTLRegion MPSRectNoClip = {{0, 0, 0}, {18446744073709551615ULL, 18446744073709551615ULL, 18446744073709551615ULL}};
