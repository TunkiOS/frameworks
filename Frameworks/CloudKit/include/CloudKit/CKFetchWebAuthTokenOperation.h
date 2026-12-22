#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.2), tvos(9.1), watchos(3.0))
@interface CKFetchWebAuthTokenOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAPIToken:(nonnull NSString *)APIToken;
@property (copy, nonatomic, nullable) NSString *APIToken;
@property (copy, nonatomic, nullable) void (^fetchWebAuthTokenCompletionBlock)(NSString * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(9.2), macos(10.11), tvos(9.1), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
