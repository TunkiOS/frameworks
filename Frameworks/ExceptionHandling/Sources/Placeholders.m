// Placeholder bodies for what ExceptionHandling declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ExceptionHandling/ExceptionHandling.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ExceptionHandling: %s is not implemented\n", name);
    abort();
}

void NSExceptionHandlerResume(void) { Stop(__func__); }

@implementation NSExceptionHandler
+ (NSExceptionHandler *)defaultExceptionHandler { Stop(__func__); }
- (void)setExceptionHandlingMask:(NSUInteger)aMask { Stop(__func__); }
- (NSUInteger)exceptionHandlingMask { Stop(__func__); }
- (void)setExceptionHangingMask:(NSUInteger)aMask { Stop(__func__); }
- (NSUInteger)exceptionHangingMask { Stop(__func__); }
- (void)setDelegate:(id)anObject { Stop(__func__); }
- (id)delegate { Stop(__func__); }
@end
