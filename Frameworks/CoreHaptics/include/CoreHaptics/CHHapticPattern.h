#pragma once
#include <os/availability.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

@class CHHapticEvent;
@class CHHapticDynamicParameter;
@class CHHapticParameterCurve;
typedef NSString *CHHapticPatternKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyVersion API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyPattern API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEvent API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventType API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyTime API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventDuration API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventWaveformPath API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventParameters API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventWaveformUseVolumeEnvelope API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyEventWaveformLoopEnabled API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), macCatalyst(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyParameter API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyParameterID API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyParameterValue API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyParameterCurve API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticPatternKey CHHapticPatternKeyParameterCurveControlPoints API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticPattern : NSObject
@property (readonly, nonatomic) NSTimeInterval duration;
- (nullable instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithEvents:(nonnull NSArray<CHHapticEvent *> *)events parameters:(nonnull NSArray<CHHapticDynamicParameter *> *)parameters error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithEvents:(nonnull NSArray<CHHapticEvent *> *)events parameterCurves:(nonnull NSArray<CHHapticParameterCurve *> *)parameterCurves error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<CHHapticPatternKey,id> *)patternDict error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)ahapURL error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), macCatalyst(16.0)) API_UNAVAILABLE(watchos);
- (nullable NSDictionary<CHHapticPatternKey,id> *)exportDictionaryAndReturnError:(NSError * _Nullable * _Nullable)outError __attribute__((swift_error(null_result)));
@end

#ifdef __cplusplus
}
#endif
