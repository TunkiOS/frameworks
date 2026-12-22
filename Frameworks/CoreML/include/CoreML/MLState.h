#pragma once
#include <os/availability.h>
#import <CoreML/MLExport.h>
#import <Foundation/Foundation.h>

@class MLMultiArray;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted))
@interface MLState : NSObject
- (void)getMultiArrayForStateNamed:(nonnull NSString *)stateName handler:(nonnull void (^)(MLMultiArray * _Nonnull))handler __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
