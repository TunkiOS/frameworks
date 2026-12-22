#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityIntentToStore : NSObject <NSCopying>
@property (readonly, nonatomic, class) PKIdentityIntentToStore *willNotStoreIntent NS_SWIFT_NAME(willNotStore) __attribute__((swift_name("willNotStore")));
@property (readonly, nonatomic, class) PKIdentityIntentToStore *mayStoreIntent NS_SWIFT_NAME(mayStore) __attribute__((swift_name("mayStore")));
+ (nonnull instancetype)mayStoreIntentForDays:(NSInteger)days __attribute__((swift_name("mayStore(days:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
