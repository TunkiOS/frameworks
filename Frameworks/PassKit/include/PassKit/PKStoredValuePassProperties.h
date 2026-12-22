#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKPass;
@class PKStoredValuePassBalance;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), watchos(8.0))
@interface PKStoredValuePassProperties : NSObject
+ (nullable instancetype)passPropertiesForPass:(nonnull PKPass *)pass;
@property (readonly, getter=isBlacklisted, assign, nonatomic) BOOL blacklisted API_DEPRECATED("No longer supported.", ios(15.0, 15.0), macos(12.0, 12.0), watchos(8.0, 8.0));
@property (readonly, getter=isBlocked, assign, nonatomic) BOOL blocked __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@property (readonly, copy, nonatomic, nullable) NSDate *expirationDate;
@property (readonly, copy, nonatomic) NSArray<PKStoredValuePassBalance *> * _Nonnull balances;
@end

#ifdef __cplusplus
}
#endif
