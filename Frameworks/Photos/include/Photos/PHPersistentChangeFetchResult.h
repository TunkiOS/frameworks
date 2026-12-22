#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PHChange;
@class PHPersistentChange;
@class PHPersistentChangeToken;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13), ios(16), tvos(16))
@interface PHPersistentChangeFetchResult : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)enumerateChangesWithBlock:(nonnull void (^)(PHPersistentChange * _Nonnull __strong, BOOL * _Nonnull))block __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
