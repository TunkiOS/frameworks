#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <CoreMedia/CMSampleBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos)
@interface AVCaptureSpatialAudioMetadataSampleGenerator : NSObject
@property (readonly, nonatomic) CMFormatDescriptionRef _Nonnull timedMetadataSampleBufferFormatDescription;
- (OSStatus)analyzeAudioSample:(nonnull CMSampleBufferRef)sbuf;
- (nullable CMSampleBufferRef)newTimedMetadataSampleBufferAndResetAnalyzer;
- (void)resetAnalyzer;
@end

#ifdef __cplusplus
}
#endif
