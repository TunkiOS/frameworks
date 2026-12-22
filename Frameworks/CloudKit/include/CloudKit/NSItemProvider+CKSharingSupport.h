#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKShare;
@class CKContainer;
@class CKAllowedSharingOptions;
typedef void (^CKSharePreparationCompletionHandler)(CKShare * _Nullable __strong, NSError * _Nullable) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
typedef void (^CKSharePreparationHandler)(CKSharePreparationCompletionHandler _Nonnull) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

@interface NSItemProvider(CKSharingSupport)
- (void)registerCKShareWithContainer:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions preparationHandler:(nonnull CKSharePreparationHandler)preparationHandler API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
- (void)registerCKShare:(nonnull CKShare *)share container:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
@end
