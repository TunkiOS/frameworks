#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0))
@interface PKPaymentMerchantSession : NSObject
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary *)dictionary;
@end

#ifdef __cplusplus
}
#endif
