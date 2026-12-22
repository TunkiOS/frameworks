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

/// When to save over what the server has.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKRecordSavePolicy : NSInteger {
    /// Only if nobody has changed it.
    CKRecordSaveIfServerRecordUnchanged = 0,
    /// Always, but only the fields that were set.
    CKRecordSaveChangedKeys = 1,
    /// Always, with all fields.
    CKRecordSaveAllKeys = 2
};

/// Saves and deletes records.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKModifyRecordsOperation : CKDatabaseOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that saves some records and deletes others.
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)records recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDs;
/// The records to save.
@property (copy, nonatomic, nullable) NSArray<CKRecord *> *recordsToSave;
/// The records to delete.
@property (copy, nonatomic, nullable) NSArray<CKRecordID *> *recordIDsToDelete;
/// When to save over what the server has.
@property (assign, nonatomic) CKRecordSavePolicy savePolicy;
/// Data of the program's that says how far it is.
@property (copy, nonatomic, nullable) NSData *clientChangeTokenData;
/// Whether all are saved if one in the same zone fails.
@property (assign, nonatomic) BOOL atomic __attribute__((swift_name("isAtomic")));
/// Called while a record's files are on their way, with a number from 0 to 1.
@property (copy, nonatomic, nullable) void (^perRecordProgressBlock)(CKRecord * _Nonnull __strong, double);
/// Called for each record. `perRecordSaveBlock` has taken its place.
@property (copy, nonatomic, nullable) void (^perRecordCompletionBlock)(CKRecord * _Nonnull __strong, NSError * _Nullable) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(3.0, 8.0));
/// Called for each record to save, with the record or an error.
@property (copy, nonatomic, nullable) void (^perRecordSaveBlock)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called for each record to delete, with an error if that failed.
@property (copy, nonatomic, nullable) void (^perRecordDeleteBlock)(CKRecordID * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^modifyRecordsCompletionBlock)(NSArray<CKRecord *> * _Nullable __strong, NSArray<CKRecordID *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0), macos(10.10), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
