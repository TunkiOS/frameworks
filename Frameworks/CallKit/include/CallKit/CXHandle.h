#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXHandleType : NSInteger;
typedef enum CXHandleType CXHandleType;

enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXHandleType : NSInteger {
    CXHandleTypeGeneric = 1,
    CXHandleTypePhoneNumber = 2,
    CXHandleTypeEmailAddress = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXHandle : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) CXHandleType type;
@property (readonly, copy, nonatomic) NSString * _Nonnull value;
- (nonnull instancetype)initWithType:(CXHandleType)type value:(nonnull NSString *)value __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)isEqualToHandle:(nonnull CXHandle *)handle;
@end

#ifdef __cplusplus
}
#endif
