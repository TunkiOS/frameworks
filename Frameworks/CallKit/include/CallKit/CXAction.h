#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXAction : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
@property (readonly, getter=isComplete, assign, nonatomic) BOOL complete;
@property (readonly, nonatomic, strong) NSDate * _Nonnull timeoutDate;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (void)fulfill;
- (void)fail;
@end

#ifdef __cplusplus
}
#endif
