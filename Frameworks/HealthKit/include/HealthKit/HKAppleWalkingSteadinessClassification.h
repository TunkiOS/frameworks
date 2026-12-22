#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKAppleWalkingSteadinessClassification : NSInteger;
typedef enum HKAppleWalkingSteadinessClassification HKAppleWalkingSteadinessClassification;

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) HKAppleWalkingSteadinessClassification : NSInteger {
    HKAppleWalkingSteadinessClassificationOK __attribute__((swift_name("ok"))) = 1,
    HKAppleWalkingSteadinessClassificationLow,
    HKAppleWalkingSteadinessClassificationVeryLow
};
__attribute__((visibility("default"))) extern BOOL HKAppleWalkingSteadinessClassificationForQuantity(HKQuantity * _Nonnull value, HKAppleWalkingSteadinessClassification * _Nonnull classificationOut, NSError * _Nullable * _Nullable errorOut) API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern HKQuantity * _Nonnull HKAppleWalkingSteadinessMinimumQuantityForClassification(HKAppleWalkingSteadinessClassification classification) API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern HKQuantity * _Nonnull HKAppleWalkingSteadinessMaximumQuantityForClassification(HKAppleWalkingSteadinessClassification classification) API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
