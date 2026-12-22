#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCPeerID : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)myDisplayName __attribute__((objc_designated_initializer));
@property (readonly, atomic) NSString * _Nonnull displayName;
@end

#ifdef __cplusplus
}
#endif
