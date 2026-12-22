// Placeholder bodies for what MediaAccessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaAccessibility/MAAudibleMedia.h>
#import <MediaAccessibility/MACaptionAppearance.h>
#import <MediaAccessibility/MAFlashingLightsProcessing.h>
#import <MediaAccessibility/MAImageCaptioning.h>
#import <MediaAccessibility/MAMusicHaptics.h>
#import <MediaAccessibility/MAVideoAccommodations.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreText\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaAccessibility: %s is not implemented\n", name);
    abort();
}


@implementation MAFlashingLightsProcessor
- (BOOL)canProcessSurface:(nonnull IOSurfaceRef)surface { Stop(__func__); }
- (nonnull MAFlashingLightsProcessorResult *)processSurface:(nonnull IOSurfaceRef)inSurface outSurface:(nonnull IOSurfaceRef)outSurface timestamp:(CFAbsoluteTime)timestamp options:(NSDictionary<MAFlashingLightsProcessorOptionKey,id> * _Nullable)options { Stop(__func__); }
@end

@implementation MAFlashingLightsProcessorResult
- (BOOL)surfaceProcessed { Stop(__func__); }
- (float)mitigationLevel { Stop(__func__); }
- (float)intensityLevel { Stop(__func__); }
@end

@implementation MAMusicHapticsManager
+ (MAMusicHapticsManager *)sharedManager { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)checkHapticTrackAvailabilityForMediaMatchingCode:(nonnull NSString *)internationalStandardRecordingCode completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (nullable id<NSCopying>)addStatusObserver:(nonnull void (^)(NSString * _Nonnull __strong, BOOL))statusHandler { Stop(__func__); }
- (void)removeStatusObserver:(nonnull id<NSCopying>)registrationToken { Stop(__func__); }
@end
