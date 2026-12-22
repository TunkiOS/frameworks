#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macCatalyst(26.0), visionos(26.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface TKSmartCardTokenRegistrationManager : NSObject
@property (readonly, class) TKSmartCardTokenRegistrationManager * _Nonnull defaultManager;
@property (readonly) NSArray<NSString *> * _Nonnull registeredSmartCardTokens;
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)registerSmartCardWithTokenID:(nonnull NSString *)tokenID promptMessage:(nonnull NSString *)promptMessage error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("registerSmartCard(tokenID:promptMessage:)")));
- (BOOL)unregisterSmartCardWithTokenID:(nonnull NSString *)tokenID error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("unregisterSmartCard(tokenID:)")));
@end

#ifdef __cplusplus
}
#endif
