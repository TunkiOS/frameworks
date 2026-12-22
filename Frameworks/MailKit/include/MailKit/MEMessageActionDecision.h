#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class MEMessageAction;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessageActionDecision : NSObject <NSSecureCoding>
@property (readonly, class) MEMessageActionDecision * _Nonnull invokeAgainWithBody;
+ (nonnull instancetype)decisionApplyingAction:(nonnull MEMessageAction *)action __attribute__((swift_name("action(_:)")));
+ (nonnull instancetype)decisionApplyingActions:(nonnull NSArray<MEMessageAction *> *)actions __attribute__((swift_name("actions(_:)")));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#else
API_UNAVAILABLE(ios) int (id);
API_UNAVAILABLE(ios) int (id);
API_UNAVAILABLE(ios) int (id);
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
