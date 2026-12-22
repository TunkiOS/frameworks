#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.5), macos(11.3), watchos(7.3)) API_UNAVAILABLE(tvos)
@interface INCallGroup : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithGroupName:(nullable NSString *)groupName groupId:(nullable NSString *)groupId __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *groupName;
@property (readonly, copy, atomic, nullable) NSString *groupId;
@end

#ifdef __cplusplus
}
#endif
