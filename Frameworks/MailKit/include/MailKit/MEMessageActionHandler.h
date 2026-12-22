#pragma once
#include <os/availability.h>

@class MEMessage;
@class MEMessageAction;
@class MEMessageActionDecision;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEMessageActionHandler <NSObject>
- (void)decideActionForMessage:(nonnull MEMessage *)message completionHandler:(nonnull void (^)(MEMessageActionDecision * _Nullable))completionHandler __attribute__((swift_name("decideAction(for:completionHandler:)")));
@optional
@property (readonly, copy) NSArray<NSString *> * _Nonnull requiredHeaders;
@end

#ifdef __cplusplus
}
#endif
