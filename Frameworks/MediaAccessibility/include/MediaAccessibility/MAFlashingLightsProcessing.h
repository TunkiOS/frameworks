#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MediaAccessibility/MADefinitions.h>
#import <IOSurface/IOSurfaceRef.h>

@class MAFlashingLightsProcessorResult;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0)) __attribute__((swift_private))
@interface MAFlashingLightsProcessorResult : NSObject
@property (readonly, nonatomic) BOOL surfaceProcessed;
@property (readonly, nonatomic) float mitigationLevel;
@property (readonly, nonatomic) float intensityLevel;
@end

typedef NSString *MAFlashingLightsProcessorOptionKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("MAFlashingLightsProcessor.OptionKey")));
typedef NSString *MAFlashingLightsProcessorOptionKey __attribute__((swift_wrapper(struct)));
@class MAFlashingLightsProcessor;

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0))
@interface MAFlashingLightsProcessor : NSObject
- (BOOL)canProcessSurface:(nonnull IOSurfaceRef)surface;
- (nonnull MAFlashingLightsProcessorResult *)processSurface:(nonnull IOSurfaceRef)inSurface outSurface:(nonnull IOSurfaceRef)outSurface timestamp:(CFAbsoluteTime)timestamp options:(NSDictionary<MAFlashingLightsProcessorOptionKey,id> * _Nullable)options __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
