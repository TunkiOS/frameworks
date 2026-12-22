#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKAddress : NSObject
- (nullable instancetype)initWithFullAddress:(nonnull NSString *)fullAddress shortAddress:(nullable NSString *)shortAddress;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull fullAddress;
@property (readonly, copy, nonatomic, nullable) NSString *shortAddress;
@end

#ifdef __cplusplus
}
#endif
