// The constants ParavirtualizedGraphics exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ParavirtualizedGraphics/ParavirtualizedGraphics.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

NSErrorDomain PGResumeErrorDomain = @"PGResumeErrorDomain";
