#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("TKTokenWatcher.TokenInfo")))
@interface TKTokenWatcherTokenInfo : NSObject
@property (readonly, nonatomic) NSString * _Nonnull tokenID;
@property (readonly, nonatomic, nullable) NSString *slotName;
@property (readonly, nonatomic, nullable) NSString *driverName;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenWatcher : NSObject
@property (readonly) NSArray<NSString *> * _Nonnull tokenIDs;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithInsertionHandler:(nonnull void (^)(NSString * _Nonnull))insertionHandler API_DEPRECATED("No longer supported.", macos(10.12, 10.13), ios(10.0, 11.0));
- (void)setInsertionHandler:(nonnull void (^)(NSString * _Nonnull))insertionHandler API_AVAILABLE(macos(10.13), ios(11.0));
- (void)addRemovalHandler:(nonnull void (^)(NSString * _Nonnull))removalHandler forTokenID:(nonnull NSString *)tokenID;
- (nullable TKTokenWatcherTokenInfo *)tokenInfoForTokenID:(nonnull NSString *)tokenID API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
