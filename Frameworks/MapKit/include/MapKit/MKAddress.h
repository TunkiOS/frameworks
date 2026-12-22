#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An address as text.
API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKAddress : NSObject
/// Makes an address from its long and short text, or returns nil if there is nothing in it.
- (nullable instancetype)initWithFullAddress:(nonnull NSString *)fullAddress shortAddress:(nullable NSString *)shortAddress;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// All of it.
@property (readonly, copy, nonatomic) NSString * _Nonnull fullAddress;
/// The most important part.
@property (readonly, copy, nonatomic, nullable) NSString *shortAddress;
@end

#ifdef __cplusplus
}
#endif
