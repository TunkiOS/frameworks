#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#import <SoundAnalysis/SNDefines.h>
#import <SoundAnalysis/SNResult.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface SNAudioStreamAnalyzer : NSObject
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)addRequest:(nonnull id<SNRequest>)request withObserver:(nonnull id<SNResultsObserving>)observer error:(NSError * _Nullable * _Nullable)error;
- (void)removeRequest:(nonnull id<SNRequest>)request;
- (void)removeAllRequests;
- (void)analyzeAudioBuffer:(nonnull AVAudioBuffer *)audioBuffer atAudioFramePosition:(AVAudioFramePosition)audioFramePosition;
- (void)completeAnalysis;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface SNAudioFileAnalyzer : NSObject
- (nullable instancetype)initWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)addRequest:(nonnull id<SNRequest>)request withObserver:(nonnull id<SNResultsObserving>)observer error:(NSError * _Nullable * _Nullable)error;
- (void)removeRequest:(nonnull id<SNRequest>)request;
- (void)removeAllRequests;
- (void)analyze;
- (void)analyzeWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
- (void)cancelAnalysis;
@end

#ifdef __cplusplus
}
#endif
