// Placeholder bodies for what ScreenSaver declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ScreenSaver/ScreenSaver.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ScreenSaver: %s is not implemented\n", name);
    abort();
}


@implementation ScreenSaverDefaults
+ (nullable instancetype)defaultsForModuleWithName:(nonnull NSString *)inModuleName { Stop(__func__); }
@end

@implementation ScreenSaverView
+ (NSBackingStoreType)backingStoreType { Stop(__func__); }
+ (BOOL)performGammaFade { Stop(__func__); }
- (nullable instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)isPreview { Stop(__func__); }
- (NSTimeInterval)animationTimeInterval { Stop(__func__); }
- (void)setAnimationTimeInterval:(NSTimeInterval)value { Stop(__func__); }
- (void)startAnimation { Stop(__func__); }
- (void)stopAnimation { Stop(__func__); }
- (BOOL)isAnimating { Stop(__func__); }
- (void)drawRect:(NSRect)rect { Stop(__func__); }
- (void)animateOneFrame { Stop(__func__); }
- (BOOL)hasConfigureSheet { Stop(__func__); }
- (NSWindow *)configureSheet { Stop(__func__); }
- (BOOL)isPreview { Stop(__func__); }
@end
