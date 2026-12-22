#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKContainer;
@class CKShare;
@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

/// Tells what the user does in the system's own view of a share.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface CKSystemSharingUIObserver : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes an observer for a container.
- (nonnull instancetype)initWithContainer:(nonnull CKContainer *)container __attribute__((objc_designated_initializer));
/// Called when a share was saved.
@property (copy, nullable) void (^systemSharingUIDidSaveShareBlock)(CKRecordID * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private));
/// Called when something is no longer shared.
@property (copy, nullable) void (^systemSharingUIDidStopSharingBlock)(CKRecordID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
