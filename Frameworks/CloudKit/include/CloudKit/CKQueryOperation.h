#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabaseOperation.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKRecord.h>

@class CKQuery;
@class CKRecord;
@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryCursor : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) extern const NSUInteger CKQueryOperationMaximumResults API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQueryOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithQuery:(nonnull CKQuery *)query;
- (nonnull instancetype)initWithCursor:(nonnull CKQueryCursor *)cursor;
@property (copy, nonatomic, nullable) CKQuery *query;
@property (copy, nonatomic, nullable) CKQueryCursor *cursor;
@property (copy, nonatomic, nullable) CKRecordZoneID *zoneID;
@property (assign, nonatomic) NSUInteger resultsLimit;
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *desiredKeys;
@property (copy, nonatomic, nullable) void (^recordFetchedBlock)(CKRecord * _Nonnull) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(3.0, 8.0));
@property (copy, nonatomic, nullable) void (^recordMatchedBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^queryCompletionBlock)(CKQueryCursor * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
