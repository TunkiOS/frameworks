#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEAddressAnnotation : NSObject <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull MEAddressAnnotation *)errorWithLocalizedDescription:(nonnull NSString *)localizedDescription;
+ (nonnull MEAddressAnnotation *)warningWithLocalizedDescription:(nonnull NSString *)localizedDescription;
+ (nonnull MEAddressAnnotation *)successWithLocalizedDescription:(nonnull NSString *)localizedDescription;
@end

#ifdef __cplusplus
}
#endif
