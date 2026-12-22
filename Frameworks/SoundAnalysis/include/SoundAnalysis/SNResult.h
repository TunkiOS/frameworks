#pragma once
#include <os/availability.h>
#import <AVFAudio/AVFAudio.h>
#import <SoundAnalysis/SNDefines.h>
#import <SoundAnalysis/SNRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0))
@protocol SNResult <NSObject>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0))
@protocol SNResultsObserving <NSObject>
- (void)request:(nonnull id<SNRequest>)request didProduceResult:(nonnull id<SNResult>)result;
@optional
- (void)request:(nonnull id<SNRequest>)request didFailWithError:(nonnull NSError *)error;
- (void)requestDidComplete:(nonnull id<SNRequest>)request;
@end

#ifdef __cplusplus
}
#endif
