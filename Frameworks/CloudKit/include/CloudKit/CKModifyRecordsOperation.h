#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKRecord;
@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKRecordSavePolicy : NSInteger;
typedef enum CKRecordSavePolicy CKRecordSavePolicy;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKRecordSavePolicy : NSInteger {
    CKRecordSaveIfServerRecordUnchanged = 0,
    CKRecordSaveChangedKeys = 1,
    CKRecordSaveAllKeys = 2
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKModifyRecordsOperation : CKDatabaseOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)records recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDs;
@property (copy, nonatomic, nullable) NSArray<CKRecord *> *recordsToSave;
@property (copy, nonatomic, nullable) NSArray<CKRecordID *> *recordIDsToDelete;
@property (assign, nonatomic) CKRecordSavePolicy savePolicy;
@property (copy, nonatomic, nullable) NSData *clientChangeTokenData;
@property (assign, nonatomic) BOOL atomic __attribute__((swift_name("isAtomic")));
@property (copy, nonatomic, nullable) void (^perRecordProgressBlock)(CKRecord * _Nonnull __strong, double);
@property (copy, nonatomic, nullable) void (^perRecordCompletionBlock)(CKRecord * _Nonnull __strong, NSError * _Nullable) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(3.0, 8.0));
@property (copy, nonatomic, nullable) void (^perRecordSaveBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^perRecordDeleteBlock)(CKRecordID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) void (^modifyRecordsCompletionBlock)(NSArray<CKRecord *> * _Nullable __strong, NSArray<CKRecordID *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
