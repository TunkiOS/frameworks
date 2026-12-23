#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

/// What tells a record from others.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordID : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes the identifier of a record in the default zone.
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName;
/// Makes the identifier of a record in a zone.
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName zoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((objc_designated_initializer));
/// The name of the record.
@property (readonly, copy, nonatomic) NSString * _Nonnull recordName;
/// The zone it is in.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@end

#ifdef __cplusplus
}
#endif
