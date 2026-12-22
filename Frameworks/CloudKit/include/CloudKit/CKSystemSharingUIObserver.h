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

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface CKSystemSharingUIObserver : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithContainer:(nonnull CKContainer *)container __attribute__((objc_designated_initializer));
@property (copy, nullable) void (^systemSharingUIDidSaveShareBlock)(CKRecordID * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private));
@property (copy, nullable) void (^systemSharingUIDidStopSharingBlock)(CKRecordID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
