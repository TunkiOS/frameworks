#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKAsset.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKReference.h>
#import <CoreLocation/CLLocation.h>

@class CKRecordID;
@class CKRecordZoneID;
/// The type of a record.
typedef NSString *CKRecordType;
/// The name of a field.
typedef NSString *CKRecordFieldKey;

#ifdef __cplusplus
extern "C" {
#endif

/// The type of the record that each user has.
__attribute__((visibility("default"))) extern const CKRecordType _Nonnull CKRecordTypeUserRecord API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));
/// Stands for a record's identifier in queries.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
/// Stands for who made a record in queries.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordCreatorUserRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
/// Stands for when a record was made in queries.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordCreationDateKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
/// Stands for who last changed a record in queries.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordLastModifiedUserRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
/// Stands for when a record was last changed in queries.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordModificationDateKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
/// Stands for the record that a record is under.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordParentKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Stands for the share of a record.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordShareKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

/// What a field can have.
@protocol CKRecordValue <NSObject>
@end

/// Fields with names, which are kept in the cloud.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecord : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a record of a type in the default zone, with a new identifier.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType;
/// Makes a record of a type with an identifier.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType recordID:(nonnull CKRecordID *)recordID;
/// Makes a record of a type in a zone, with a new identifier.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType zoneID:(nonnull CKRecordZoneID *)zoneID;
/// The type.
@property (readonly, copy) CKRecordType _Nonnull recordType;
/// The identifier.
@property (readonly, copy) CKRecordID * _Nonnull recordID;
/// The version of the record, which the server sets.
@property (readonly, copy, nullable) NSString *recordChangeTag;
/// Who made it.
@property (readonly, copy, nullable) CKRecordID *creatorUserRecordID;
/// When it was first saved.
@property (readonly, copy, nullable) NSDate *creationDate;
/// Who last changed it.
@property (readonly, copy, nullable) CKRecordID *lastModifiedUserRecordID;
/// When it was last saved.
@property (readonly, copy, nullable) NSDate *modificationDate;
/// The value of a field.
- (nullable __kindof id<CKRecordValue>)objectForKey:(nonnull CKRecordFieldKey)key;
/// Sets a field, or removes it with nil.
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKey:(nonnull CKRecordFieldKey)key;
/// The names of the fields that have values.
- (nonnull NSArray<CKRecordFieldKey> *)allKeys;
/// The words in the fields, for searching.
- (nonnull NSArray<NSString *> *)allTokens;
/// The value of a field, for subscripts.
- (nullable __kindof id<CKRecordValue>)objectForKeyedSubscript:(nonnull CKRecordFieldKey)key;
/// Sets a field, for subscripts.
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKeyedSubscript:(nonnull CKRecordFieldKey)key;
/// The fields that were set since the record was fetched or saved.
- (nonnull NSArray<CKRecordFieldKey> *)changedKeys;
/// Writes what the server needs to know the record again, but not the fields.
- (void)encodeSystemFieldsWithCoder:(nonnull NSCoder *)coder;
/// The share of this record.
@property (readonly, copy, nullable) CKReference *share API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// The record that this one is shared with.
@property (copy, nullable) CKReference *parent API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Makes this record be shared with another.
- (void)setParentReferenceFromRecord:(nullable CKRecord *)parentRecord API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Makes this record be shared with the one with an identifier.
- (void)setParentReferenceFromRecordID:(nullable CKRecordID *)parentRecordID API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
@end

/// Text can be a field.
@interface NSString(CKRecordValue) <CKRecordValue>
@end

/// Numbers can be fields.
@interface NSNumber(CKRecordValue) <CKRecordValue>
@end

/// Arrays of the other types can be fields.
@interface NSArray(CKRecordValue) <CKRecordValue>
@end

/// Dates can be fields.
@interface NSDate(CKRecordValue) <CKRecordValue>
@end

/// Data can be a field.
@interface NSData(CKRecordValue) <CKRecordValue>
@end

/// References can be fields.
@interface CKReference(CKRecordValue) <CKRecordValue>
@end

/// Files can be fields.
@interface CKAsset(CKRecordValue) <CKRecordValue>
@end

/// Places can be fields.
@interface CLLocation(CKRecordValue) <CKRecordValue>
@end

/// Something with fields.
API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0))
@protocol CKRecordKeyValueSetting <NSObject>
/// The value of a field.
- (nullable __kindof id<CKRecordValue>)objectForKey:(nonnull CKRecordFieldKey)key;
/// Sets a field, or removes it with nil.
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKey:(nonnull CKRecordFieldKey)key;
/// The value of a field, for subscripts.
- (nullable __kindof id<CKRecordValue>)objectForKeyedSubscript:(nonnull CKRecordFieldKey)key;
/// Sets a field, for subscripts.
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKeyedSubscript:(nonnull CKRecordFieldKey)key;
/// The names of the fields that have values.
- (nonnull NSArray<CKRecordFieldKey> *)allKeys;
/// The fields that were set since they were fetched or saved.
- (nonnull NSArray<CKRecordFieldKey> *)changedKeys;
@end

/// The fields that are encrypted.
API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0))
@interface CKRecord(CKRecordKeyValueSettingConformance) <CKRecordKeyValueSetting>
/// Fields that are encrypted on this device before they are sent.
@property (readonly, copy) id<CKRecordKeyValueSetting> _Nonnull encryptedValues API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
