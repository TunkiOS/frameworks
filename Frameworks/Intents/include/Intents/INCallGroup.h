#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Several people who are called together.
API_AVAILABLE(ios(14.5), macos(11.3), watchos(7.3)) API_UNAVAILABLE(tvos)
@interface INCallGroup : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithGroupName:(nullable NSString *)groupName groupId:(nullable NSString *)groupId __attribute__((objc_designated_initializer));
/// The group name.
@property (readonly, copy, atomic, nullable) NSString *groupName;
/// The group id.
@property (readonly, copy, atomic, nullable) NSString *groupId;
@end

#ifdef __cplusplus
}
#endif
