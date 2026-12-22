#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordZoneID;
@class CKReference;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKRecordZoneCapabilities : NSUInteger;
typedef enum CKRecordZoneCapabilities CKRecordZoneCapabilities;

/// What a zone can do.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKRecordZoneCapabilities : NSUInteger {
    /// Tell what has changed.
    CKRecordZoneCapabilityFetchChanges = 1 << 0,
    /// Save several records or none.
    CKRecordZoneCapabilityAtomic = 1 << 1,
    /// Share single records.
    CKRecordZoneCapabilitySharing API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) = 1 << 2,
    /// Be shared as a whole.
    CKRecordZoneCapabilityZoneWideSharing API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 1 << 3
};
enum __attribute__((enum_extensibility(open))) CKRecordZoneEncryptionScope : NSInteger;
typedef enum CKRecordZoneEncryptionScope CKRecordZoneEncryptionScope API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// What has a key of its own.
enum CKRecordZoneEncryptionScope : NSInteger {
    /// Each record.
    CKRecordZoneEncryptionScopePerRecord,
    /// The zone.
    CKRecordZoneEncryptionScopePerZone
};
/// The name of the zone that each database has.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKRecordZoneDefaultName API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

/// Records that belong together.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZone : NSObject <NSSecureCoding, NSCopying>
/// The zone that each database has.
+ (nonnull CKRecordZone *)defaultRecordZone;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a zone with a name.
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName;
/// Makes a zone with an identifier.
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID;
/// The identifier.
@property (readonly, copy) CKRecordZoneID * _Nonnull zoneID;
/// What it can do, once it was fetched.
@property (readonly, assign) CKRecordZoneCapabilities capabilities;
/// The share of the whole zone.
@property (readonly, copy, nullable) CKReference *share API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// What has a key of its own.
@property (assign) CKRecordZoneEncryptionScope encryptionScope API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
