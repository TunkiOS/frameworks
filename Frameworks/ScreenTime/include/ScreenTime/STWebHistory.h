#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *STWebHistoryProfileIdentifier __attribute__((swift_wrapper(struct))) __attribute__((swift_name("STWebHistory.ProfileIdentifier"))) API_AVAILABLE(macos(15.4), ios(18.4));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0))
@interface STWebHistory : NSObject
- (nullable instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier profileIdentifier:(nullable STWebHistoryProfileIdentifier)profileIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4), ios(18.4));
- (nonnull instancetype)initWithProfileIdentifier:(nullable STWebHistoryProfileIdentifier)profileIdentifier API_AVAILABLE(macos(15.4), ios(18.4));
- (nullable instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier error:(NSError * _Nullable * _Nullable)error;
- (void)fetchHistoryDuringInterval:(nonnull NSDateInterval *)interval completionHandler:(nonnull void (^)(NSSet<NSURL *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.4), ios(18.4)) __attribute__((swift_name("fetchHistory(during:completionHandler:)")));
- (void)fetchAllHistoryWithCompletionHandler:(nonnull void (^)(NSSet<NSURL *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.4), ios(18.4));
- (void)deleteHistoryForURL:(nonnull NSURL *)url __attribute__((swift_name("deleteHistory(for:)")));
- (void)deleteHistoryDuringInterval:(nonnull NSDateInterval *)interval __attribute__((swift_name("deleteHistory(during:)")));
- (void)deleteAllHistory;
@end

#ifdef __cplusplus
}
#endif
