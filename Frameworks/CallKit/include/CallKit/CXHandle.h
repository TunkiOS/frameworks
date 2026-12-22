#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXHandleType : NSInteger;
typedef enum CXHandleType CXHandleType;

/// What kind of address a handle is.
enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXHandleType : NSInteger {
    /// Any other, such as a user name.
    CXHandleTypeGeneric = 1,
    /// A phone number.
    CXHandleTypePhoneNumber = 2,
    /// An email address.
    CXHandleTypeEmailAddress = 3
};

/// How someone can be called.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXHandle : NSObject <NSCopying, NSSecureCoding>
/// What kind of address it is.
@property (readonly, nonatomic) CXHandleType type;
/// The address.
@property (readonly, copy, nonatomic) NSString * _Nonnull value;
/// Makes a handle.
- (nonnull instancetype)initWithType:(CXHandleType)type value:(nonnull NSString *)value __attribute__((objc_designated_initializer));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Whether another handle has the same type and address.
- (BOOL)isEqualToHandle:(nonnull CXHandle *)handle;
@end

#ifdef __cplusplus
}
#endif
