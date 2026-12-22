#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something to do with calls, which a provider is asked to carry out.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXAction : NSObject <NSCopying, NSSecureCoding>
/// What tells the action from others.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
/// Whether it was carried out or failed.
@property (readonly, getter=isComplete, assign, nonatomic) BOOL complete;
/// When it is too late to carry it out.
@property (readonly, nonatomic, strong) NSDate * _Nonnull timeoutDate;
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Says that it was carried out.
- (void)fulfill;
/// Says that it couldn't be carried out.
- (void)fail;
@end

#ifdef __cplusplus
}
#endif
