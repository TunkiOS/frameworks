#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) __attribute__((swift_name("MKMapItem.Identifier")))
@interface MKMapItemIdentifier : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithIdentifierString:(nonnull NSString *)string __attribute__((swift_name("init(rawValue:)")));
@property (readonly, nonatomic) NSString *identifierString NS_SWIFT_NAME(rawValue) __attribute__((swift_name("rawValue")));
@end

#ifdef __cplusplus
}
#endif
