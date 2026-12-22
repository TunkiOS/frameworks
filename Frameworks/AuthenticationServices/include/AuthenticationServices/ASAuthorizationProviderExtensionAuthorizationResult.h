#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationProviderExtensionAuthorizationResult : NSObject
- (nonnull instancetype)initWithHTTPAuthorizationHeaders:(nonnull NSDictionary<NSString *,NSString *> *)httpAuthorizationHeaders __attribute__((swift_name("init(httpAuthorizationHeaders:)"))) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)initWithHTTPResponse:(nonnull NSHTTPURLResponse *)httpResponse httpBody:(nullable NSData *)httpBody __attribute__((swift_name("init(httpResponse:httpBody:)"))) API_UNAVAILABLE(watchos, tvos);
@property (nonatomic, nullable) NSDictionary<NSString *,NSString *> *httpAuthorizationHeaders;
@property (copy, nonatomic, nullable) NSHTTPURLResponse *httpResponse;
@property (nonatomic, nullable) NSData *httpBody;
@property (nonatomic) NSArray *privateKeys __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
