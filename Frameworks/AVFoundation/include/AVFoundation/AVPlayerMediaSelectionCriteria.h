#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a player should choose.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerMediaSelectionCriteria : NSObject {
@private
    void *_criteriaInternal;
}
/// The languages, the best first, or nil.
@property (readonly, nonatomic, nullable) NSArray<NSString *> *preferredLanguages;
/// The characteristics it should have, the most important first, or nil.
@property (readonly, nonatomic, nullable) NSArray<AVMediaCharacteristic> *preferredMediaCharacteristics;
/// The characteristics it must have, or nil.
@property (readonly, nonatomic, nullable) NSArray<AVMediaCharacteristic> *principalMediaCharacteristics API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0), visionos(1.0));
/// Makes some from languages and characteristics.
- (nonnull instancetype)initWithPreferredLanguages:(nullable NSArray<NSString *> *)preferredLanguages preferredMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics;
/// Makes some that also say what is a must.
- (nonnull instancetype)initWithPrincipalMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)principalMediaCharacteristics preferredLanguages:(nullable NSArray<NSString *> *)preferredLanguages preferredMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
