#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationProviderExtensionLoginManager;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface ASAuthorizationProviderExtensionUserLoginConfiguration : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull loginUserName;
- (nonnull instancetype)initWithLoginUserName:(nonnull NSString *)loginUserName;
- (BOOL)setCustomAssertionRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
- (BOOL)setCustomAssertionRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
- (BOOL)setCustomLoginRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
- (BOOL)setCustomLoginRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
