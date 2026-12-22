#pragma once
#include <os/availability.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <Foundation/Foundation.h>

@class VSAutoSignInToken;
@class VSUserAccount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) VSUserAccountQueryOptions : NSInteger;
typedef enum VSUserAccountQueryOptions VSUserAccountQueryOptions;

enum __attribute__((swift_name("VSUserAccountManager.QueryOptions"))) API_AVAILABLE(ios(16.4), tvos(16.4), macos(13.3)) API_UNAVAILABLE(watchos, macCatalyst) VSUserAccountQueryOptions : NSInteger {
    VSUserAccountQueryNone = 0,
    VSUserAccountQueryAllDevices
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), tvos(16.4), macos(13.3)) API_UNAVAILABLE(watchos, macCatalyst)
@interface VSUserAccountManager : NSObject
@property (readonly, nonatomic, class) VSUserAccountManager * _Nonnull sharedUserAccountManager;
- (void)updateUserAccount:(nonnull VSUserAccount *)account completion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_private));
- (void)queryUserAccountsWithOptions:(VSUserAccountQueryOptions)options completion:(nonnull void (^)(NSArray<VSUserAccount *> * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_private));
- (void)queryAutoSignInTokenWithCompletionHandler:(nonnull void (^)(VSAutoSignInToken * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_private)) API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos, macCatalyst);
- (void)deleteAutoSignInTokenWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completion __attribute__((swift_private)) API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
