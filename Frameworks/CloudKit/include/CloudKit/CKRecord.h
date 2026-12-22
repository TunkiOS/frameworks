#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKAsset.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKReference.h>
#import <CoreLocation/CLLocation.h>

@class CKRecordID;
@class CKRecordZoneID;
typedef NSString *CKRecordType;
typedef NSString *CKRecordFieldKey;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CKRecordType _Nonnull CKRecordTypeUserRecord API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordCreatorUserRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordCreationDateKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordLastModifiedUserRecordIDKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordModificationDateKey API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordParentKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKRecordShareKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

@protocol CKRecordValue <NSObject>
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecord : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType;
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType recordID:(nonnull CKRecordID *)recordID;
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType zoneID:(nonnull CKRecordZoneID *)zoneID;
@property (readonly, copy) CKRecordType _Nonnull recordType;
@property (readonly, copy) CKRecordID * _Nonnull recordID;
@property (readonly, copy, nullable) NSString *recordChangeTag;
@property (readonly, copy, nullable) CKRecordID *creatorUserRecordID;
@property (readonly, copy, nullable) NSDate *creationDate;
@property (readonly, copy, nullable) CKRecordID *lastModifiedUserRecordID;
@property (readonly, copy, nullable) NSDate *modificationDate;
- (nullable __kindof id<CKRecordValue>)objectForKey:(nonnull CKRecordFieldKey)key;
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKey:(nonnull CKRecordFieldKey)key;
- (nonnull NSArray<CKRecordFieldKey> *)allKeys;
- (nonnull NSArray<NSString *> *)allTokens;
- (nullable __kindof id<CKRecordValue>)objectForKeyedSubscript:(nonnull CKRecordFieldKey)key;
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKeyedSubscript:(nonnull CKRecordFieldKey)key;
- (nonnull NSArray<CKRecordFieldKey> *)changedKeys;
- (void)encodeSystemFieldsWithCoder:(nonnull NSCoder *)coder;
@property (readonly, copy, nullable) CKReference *share API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (copy, nullable) CKReference *parent API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
- (void)setParentReferenceFromRecord:(nullable CKRecord *)parentRecord API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
- (void)setParentReferenceFromRecordID:(nullable CKRecordID *)parentRecordID API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
@end

@interface NSString(CKRecordValue) <CKRecordValue>
@end

@interface NSNumber(CKRecordValue) <CKRecordValue>
@end

@interface NSArray(CKRecordValue) <CKRecordValue>
@end

@interface NSDate(CKRecordValue) <CKRecordValue>
@end

@interface NSData(CKRecordValue) <CKRecordValue>
@end

@interface CKReference(CKRecordValue) <CKRecordValue>
@end

@interface CKAsset(CKRecordValue) <CKRecordValue>
@end

@interface CLLocation(CKRecordValue) <CKRecordValue>
@end

API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0))
@protocol CKRecordKeyValueSetting <NSObject>
- (nullable __kindof id<CKRecordValue>)objectForKey:(nonnull CKRecordFieldKey)key;
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKey:(nonnull CKRecordFieldKey)key;
- (nullable __kindof id<CKRecordValue>)objectForKeyedSubscript:(nonnull CKRecordFieldKey)key;
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKeyedSubscript:(nonnull CKRecordFieldKey)key;
- (nonnull NSArray<CKRecordFieldKey> *)allKeys;
- (nonnull NSArray<CKRecordFieldKey> *)changedKeys;
@end

API_AVAILABLE(ios(9.0), macos(10.11), watchos(3.0))
@interface CKRecord(CKRecordKeyValueSettingConformance) <CKRecordKeyValueSetting>
@property (readonly, copy) id<CKRecordKeyValueSetting> _Nonnull encryptedValues API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
