#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKShare;
@class CKContainer;
@class CKAllowedSharingOptions;
/// Takes a share that is saved, or an error.
typedef void (^CKSharePreparationCompletionHandler)(CKShare * _Nullable __strong, NSError * _Nullable) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Saves a share, and calls what it is given when that is done.
typedef void (^CKSharePreparationHandler)(CKSharePreparationCompletionHandler _Nonnull) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

/// Shares that can be sent like other things.
@interface NSItemProvider(CKSharingSupport)
/// Offers a share that is made and saved when it is needed.
- (void)registerCKShareWithContainer:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions preparationHandler:(nonnull CKSharePreparationHandler)preparationHandler API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
/// Offers a share that is saved already.
- (void)registerCKShare:(nonnull CKShare *)share container:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
@end
