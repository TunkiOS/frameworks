#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageFilterQueryRequest : NSObject <NSSecureCoding>
@property (readonly, nonatomic, nullable) NSString *sender;
@property (readonly, nonatomic, nullable) NSString *messageBody;
@property (readonly, nonatomic, nullable) NSString *receiverISOCountryCode API_AVAILABLE(ios(16.0), macCatalyst(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
