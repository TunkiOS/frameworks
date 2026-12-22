#pragma once
#include <os/availability.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

@class CHHapticDynamicParameter;
@class CHHapticParameterCurve;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(14.0)) API_UNAVAILABLE(watchos)
@protocol CHHapticPatternPlayer <NSObject>
- (BOOL)startAtTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)stopAtTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)sendParameters:(nonnull NSArray<CHHapticDynamicParameter *> *)parameters atTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)scheduleParameterCurve:(nonnull CHHapticParameterCurve *)parameterCurve atTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)cancelAndReturnError:(NSError * _Nullable * _Nullable)outError;
@property (readwrite) BOOL isMuted;
@end

typedef void (^CHHapticAdvancedPatternPlayerCompletionHandler)(NSError * _Nullable);

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(14.0)) API_UNAVAILABLE(watchos)
@protocol CHHapticAdvancedPatternPlayer <CHHapticPatternPlayer>
- (BOOL)pauseAtTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)resumeAtTime:(NSTimeInterval)time error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)seekToOffset:(NSTimeInterval)offsetTime error:(NSError * _Nullable * _Nullable)outError;
@property (readwrite) BOOL loopEnabled;
@property (readwrite) NSTimeInterval loopEnd;
@property (readwrite) float playbackRate;
@property (readwrite) BOOL isMuted;
@property (readwrite) CHHapticAdvancedPatternPlayerCompletionHandler _Nonnull completionHandler;
@end

#ifdef __cplusplus
}
#endif
