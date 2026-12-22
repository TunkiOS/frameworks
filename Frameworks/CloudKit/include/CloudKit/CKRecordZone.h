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

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKRecordZoneCapabilities : NSUInteger {
    CKRecordZoneCapabilityFetchChanges = 1 << 0,
    CKRecordZoneCapabilityAtomic = 1 << 1,
    CKRecordZoneCapabilitySharing API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) = 1 << 2,
    CKRecordZoneCapabilityZoneWideSharing API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 1 << 3
};
enum __attribute__((enum_extensibility(open))) CKRecordZoneEncryptionScope : NSInteger;
typedef enum CKRecordZoneEncryptionScope CKRecordZoneEncryptionScope API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

enum CKRecordZoneEncryptionScope : NSInteger {
    CKRecordZoneEncryptionScopePerRecord,
    CKRecordZoneEncryptionScopePerZone
};
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKRecordZoneDefaultName API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZone : NSObject <NSSecureCoding, NSCopying>
+ (nonnull CKRecordZone *)defaultRecordZone;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName;
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID;
@property (readonly, copy) CKRecordZoneID * _Nonnull zoneID;
@property (readonly, assign) CKRecordZoneCapabilities capabilities;
@property (readonly, copy, nullable) CKReference *share API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (assign) CKRecordZoneEncryptionScope encryptionScope API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
